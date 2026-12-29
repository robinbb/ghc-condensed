module Rules.Generate (
    isGeneratedCmmFile, compilerDependencies, generatePackageCode,
    generateRules, copyRules, generatedDependencies,
    templateRules, generateSettings
    ) where

import Development.Shake.FilePath
import qualified Data.ByteString.Char8 as BS
import Data.Char (isAlphaNum, isDigit)
import qualified Data.Map.Strict as Map
import qualified Data.Set as Set
import Base
import BindistConfig
import qualified Context
import Expression
import Hadrian.Oracles.TextFile (lookupStageBuildConfig)
import Oracles.Flag hiding (arSupportsAtFile, arSupportsDashL)
import Oracles.ModuleFiles
import Oracles.Setting
import Hadrian.Haskell.Cabal.Type (ContextData(cSrcs), PackageData(version))
import Hadrian.Haskell.Cabal
import Hadrian.Oracles.Cabal (readPackageData)
import Packages
import Settings
import Target
import Utilities

import GHC.Toolchain as Toolchain hiding (HsCpp(HsCpp))
import GHC.Platform.ArchOS
import Settings.Program (ghcWithInterpreter)
import UserSettings (finalStage)

-- | Track this file to rebuild generated files whenever it changes.
trackGenerateHs :: Expr ()
trackGenerateHs = expr $ need [sourcePath -/- "Rules/Generate.hs"]

primopsSource :: FilePath
primopsSource = "compiler/GHC/Builtin/primops.txt.pp"

primopsTxt :: Stage -> FilePath
primopsTxt stage = buildDir (vanillaContext stage compiler) -/- "primops.txt"

isGeneratedCmmFile :: FilePath -> Bool
isGeneratedCmmFile file =
  takeBaseName file `elem`
    [ "AutoApply"
    , "AutoApply_V16"
    , "AutoApply_V32"
    , "AutoApply_V64"
    ]

ghcInternalDependencies :: Expr [FilePath]
ghcInternalDependencies = do
    stage <- getStage
    path  <- expr $ buildPath (vanillaContext stage ghcInternal)
    return [path -/- "GHC/Internal/PrimopWrappers.hs"]

rtsDependencies :: Expr [FilePath]
rtsDependencies = do
    stage   <- getStage
    rtsPath <- expr (rtsBuildPath stage)
    jsTarget <- expr (isJsTarget stage)

    let -- headers common to native and JS RTS
        common_headers =
            [ "ghcautoconf.h", "ghcplatform.h"
            , "DerivedConstants.h"
            ]
        -- headers specific to the native RTS
        native_headers =
            [ "rts" -/- "EventTypes.h"
            , "rts" -/- "EventLogConstants.h"
            ]
        headers
          | jsTarget  = common_headers
          | otherwise = common_headers ++ native_headers
    pure $ ((rtsPath -/- "include") -/-) <$> headers

-- | The list of libc symbols, when the cabal flag static-libc-symbols adds the
-- C file that needs it.
ghciDependencies :: Expr [FilePath]
ghciDependencies = do
    path <- getBuildPath
    srcs <- getContextData cSrcs
    pure [ path -/- "LibcSymbols.h" | any (("LibcSymbols.c" ==) . takeFileName) srcs ]

compilerDependencies :: Expr [FilePath]
compilerDependencies = do
    let fixed = ("compiler" -/-) <$>
                  [ "GHC/CmmToLlvm/Version/Bounds.hs"
                  ]
    stage   <- getStage
    ghcPath <- expr $ buildPath (vanillaContext stage compiler)
    let buildSpecific = (ghcPath -/-) <$>
                  [ "primop-code-size.hs-incl"
                  , "primop-commutable.hs-incl"
                  , "primop-data-decl.hs-incl"
                  , "primop-fixity.hs-incl"
                  , "primop-effects.hs-incl"
                  , "primop-list.hs-incl"
                  , "primop-out-of-line.hs-incl"
                  , "primop-primop-info.hs-incl"
                  , "primop-strictness.hs-incl"
                  , "primop-is-work-free.hs-incl"
                  , "primop-is-cheap.hs-incl"
                  , "primop-tag.hs-incl"
                  , "primop-vector-tycons.hs-incl"
                  , "primop-vector-tys-exports.hs-incl"
                  , "primop-vector-tys.hs-incl"
                  , "primop-vector-uniques.hs-incl"
                  , "primop-docs.hs-incl"
                  , "primop-deprecations.hs-incl"
                  , "GHC/Platform/Constants.hs"
                  , "GHC/Settings/Config.hs"
                  ]
    pure $ fixed ++ buildSpecific

generatedDependencies :: Expr [FilePath]
generatedDependencies = do
    mconcat [ package compiler    ? compilerDependencies
            , package ghcInternal ? ghcInternalDependencies
            , package ghci        ? ghciDependencies
            , package rts         ? rtsDependencies
            ]

generate :: FilePath -> Context -> Expr String -> Action ()
generate file context expr = do
    contents <- interpretInContext context expr
    writeFileChanged file contents
    putSuccess $ "| Successfully generated " ++ file ++ "."

-- | Happy writes a LANGUAGE pragma for each of a fixed list of extensions
-- at the top of every parser it generates. Two of them,
-- TypeSynonymInstances and FlexibleInstances, this compiler has removed and
-- hard-coded on: the bootstrap compiler still accepts the pragmas, but the
-- stage 0 compiler, which compiles the same generated sources for stage 1,
-- rejects them as unsupported, so those two lines go.
dropRemovedPragmas :: FilePath -> Action ()
dropRemovedPragmas file = do
    src <- liftIO $ BS.readFile file
    let removed = map BS.pack [ "{-# LANGUAGE TypeSynonymInstances #-}"
                              , "{-# LANGUAGE FlexibleInstances #-}" ]
        kept = filter (`notElem` removed) (BS.lines src)
    liftIO $ BS.writeFile file (BS.unlines kept)

-- | alex and happy write a fixed block of imports into every lexer and
-- parser they generate, and an unused import is an error in this compiler
-- (DELETED-WARNINGS.md), so the imports the generated code never uses go.
-- alex 3.5 leaves the same ones unused in every lexer of this tree; happy's
-- depend on the grammar and are listed per generated file. Both are filled
-- from what the build reports; a changed grammar or generator version shows
-- up the same way. alex also writes an OPTIONS_GHC pragma per warning its
-- code raises under -Wall: the two naming flags this compiler no longer has
-- go, and the other two are respelt @-Wno-@, since the @-fno-warn-@
-- spelling is gone (DELETED-WARNINGS.md). happy's template also binds
-- @happy_list_to_list@ under @happyResume@ for its @DEBUG_TRACE@ output
-- alone, and an unused local
-- binding is an error here too, so that binding goes under the template's
-- own @HAPPY_DEBUG@ conditional in every parser.
dropUnusedTemplateImports :: Builder -> FilePath -> Action ()
dropUnusedTemplateImports builder file = do
    let edits = [ (BS.pack old, BS.pack new)
                | (b, suffix, es) <- table, b == builder, suffix `isSuffixOf` file
                , (old, new) <- es ]
    unless (null edits) $ do
        src <- liftIO $ BS.readFile file
        let fix l = case lookup l edits of
                      Nothing -> [l]
                      Just new | BS.null new -> []
                               | otherwise   -> [new]
        liftIO $ BS.writeFile file (BS.unlines (concatMap fix (BS.lines src)))
  where
    table =
      [ ( Alex, ""
        , [ ("{-# OPTIONS_GHC -fno-warn-unused-imports #-}", "") -- the flag is gone
          , ("{-# OPTIONS_GHC -fno-warn-unused-binds #-}", "") -- the flag is gone
          , ( "{-# OPTIONS_GHC -fno-warn-missing-signatures #-}"
            , "{-# OPTIONS_GHC -Wno-missing-signatures #-}" ) -- the spelling is gone
          , ( "{-# OPTIONS_GHC -fno-warn-tabs #-}", "" ) -- the flag is gone
          , ("import qualified Data.Char", "")
          , ( "import GHC.Exts (Addr#,Int#,Int(I#),(*#),(+#),(-#),(==#),(>=#),indexCharOffAddr#,indexInt16OffAddr#,indexInt32OffAddr#,int2Word#,narrow16Int#,narrow32Int#,negateInt#,or#,ord#,uncheckedShiftL#,word2Int#)"
            , "import GHC.Exts (Addr#,Int#,Int(I#),(+#),(==#),(>=#),indexInt16OffAddr#,indexInt32OffAddr#)" ) ] )
      , ( Happy, "compiler/build/GHC/Parser.hs"
        , [ ("import qualified Control.Monad as Happy_Prelude", "")
          , ("import qualified Data.Function as Happy_Prelude", "")
          , ("import qualified Data.Tuple as Happy_Prelude", "")
          , ("import qualified Data.Bits as Bits", "")
          , ("import Control.Applicative(Applicative(..))", "")
          , ("import Control.Monad (ap)", "") ] )
      , ( Happy, "compiler/build/GHC/Cmm/Parser.hs"
        , [ ("import qualified Control.Monad as Happy_Prelude", "")
          , ("import qualified Data.Function as Happy_Prelude", "")
          , ("import qualified Data.Tuple as Happy_Prelude", "")
          , ("import qualified Data.Bits as Bits", "")
          , ("import Control.Applicative(Applicative(..))", "")
          , ("import Control.Monad (ap)", "") ] )
      , ( Happy, "utils/hpc/build/Trace/Hpc/Parser.hs"
        , [ ("import qualified Data.Tuple as Happy_Prelude", "")
          , ("import qualified Data.Bits as Bits", "") ] )
      , ( Happy, ""
        , [ ( "    happy_list_to_list :: Happy_IntList -> [Happy_Prelude.Int]"
            , "#if defined(HAPPY_DEBUG)\n    happy_list_to_list :: Happy_IntList -> [Happy_Prelude.Int]" )
          , ( "      = (Happy_GHC_Exts.I# st) : happy_list_to_list sts"
            , "      = (Happy_GHC_Exts.I# st) : happy_list_to_list sts\n#endif" )
          , ( "    some_catch_state_shifts i catch_frames@(((HappyCons st sts),_):_) = try_head i st sts catch_frames"
            , "    some_catch_state_shifts i2 (catch_frame@((HappyCons st2 sts2),_):catch_frames) = try_head i2 st2 sts2" )
          , ( "        try_head i st sts catch_frames = -- PRECONDITION: head catch_frames = (HappyCons st sts)"
            , "        try_head i st sts = -- PRECONDITION: catch_frame = ((HappyCons st sts), _)" )
          , ( "            HappyFail     -> DEBUG_TRACE(\"fail.\\n\")   some_catch_state_shifts i (Happy_Prelude.tail catch_frames)"
            , "            HappyFail     -> DEBUG_TRACE(\"fail.\\n\")   some_catch_state_shifts i catch_frames" )
          , ( "            HappyAccept   -> DEBUG_TRACE(\"accept.\\n\") Happy_Prelude.Just (Happy_Prelude.head catch_frames)"
            , "            HappyAccept   -> DEBUG_TRACE(\"accept.\\n\") Happy_Prelude.Just catch_frame" )
          , ( "            HappyShift _  -> DEBUG_TRACE(\"shift.\\n\")  Happy_Prelude.Just (Happy_Prelude.head catch_frames)"
            , "            HappyShift _  -> DEBUG_TRACE(\"shift.\\n\")  Happy_Prelude.Just catch_frame" )
          , ( "              (HappyCons st1 sts1) -> try_head i st1 sts1 catch_frames"
            , "              (HappyCons st1 sts1) -> try_head i st1 sts1" )
          , ( "happyReport _ tk explist resume tks = happyReport' (tk:tks) explist (\\tks -> resume (Happy_Prelude.tail tks))"
            , "happyReport _ tk explist resume tks = happyReport' (tk:tks) explist (\\tks' -> resume (Happy_Prelude.drop 1 tks'))" )
            -- an unused pattern variable is an error here too; these
            -- template functions take arguments they never look at
          , ( "happyAccept ERROR_TOK tk st sts (_ `HappyStk` ans `HappyStk` _) ="
            , "happyAccept ERROR_TOK _ _ _ (_ `HappyStk` ans `HappyStk` _) =" )
          , ( "happyAccept j tk st sts (HappyStk ans _) ="
            , "happyAccept j _ st _ (HappyStk ans _) =" )
          , ( "happyShift new_state i tk st sts stk ="
            , "happyShift new_state _ tk st sts stk =" )
          , ( "happyDropStk n  (x `HappyStk` xs) = happyDropStk MINUS(n,(1#::Happy_Int)) xs"
            , "happyDropStk n  (_ `HappyStk` xs) = happyDropStk MINUS(n,(1#::Happy_Int)) xs" )
          , ( "happyTcHack x y = y", "happyTcHack _ y = y" )
            -- a binding that shadows another is an error here too: the
            -- error recovery's helpers rebind the names of happyResume's and
            -- happyExpectedTokens' arguments, so the outer ones are renamed
            -- (the some_catch_state_shifts and happyReport lines above too),
            -- and GET_ERROR_TOKEN's case binder names the let it initialises
          , ( "happyResume i tk st sts stk = pop_items [] st sts stk"
            , "happyResume i0 tk0 st0 sts0 stk0 = pop_items [] st0 sts0 stk0" )
          , ( "               discard_input_until_exp i tk (Happy_Prelude.reverse catch_frames_new)"
            , "               discard_input_until_exp i0 tk0 (Happy_Prelude.reverse catch_frames_new)" )
          , ( "          = (HappyCons new_state (HappyCons st sts), MK_ERROR_TOKEN(i) `HappyStk` stk):catch_frames -- MK_ERROR_TOKEN(i) is just some dummy that should not be accessed by user code"
            , "          = (HappyCons new_state (HappyCons st sts), MK_ERROR_TOKEN(i0) `HappyStk` stk):catch_frames -- MK_ERROR_TOKEN(i0) is just some dummy that should not be accessed by user code" )
          , ( "                 (\\i tk   -> discard_input_until_exp i tk catch_frames)         -- not eof"
            , "                 (\\i' tk' -> discard_input_until_exp i' tk' catch_frames)         -- not eof" )
          , ( "#  define GET_ERROR_TOKEN(x)  (case Happy_GHC_Exts.unsafeCoerce# x of { (Happy_GHC_Exts.I# i) -> i })"
            , "#  define GET_ERROR_TOKEN(x)  (case Happy_GHC_Exts.unsafeCoerce# x of { (Happy_GHC_Exts.I# err_i) -> err_i })" )
          , ( "#  define GET_ERROR_TOKEN(x)  (case x of { HappyErrorToken (Happy_GHC_Exts.I# i) -> i })"
            , "#  define GET_ERROR_TOKEN(x)  (case x of { HappyErrorToken (Happy_GHC_Exts.I# err_i) -> err_i })" )
          , ( "happyExpectedTokens st sts =", "happyExpectedTokens st0 sts0 =" )
          , ( "  Happy_Prelude.map happyTokenToString (search_shifts st sts [])"
            , "  Happy_Prelude.map happyTokenToString (search_shifts st0 sts0 [])" )
            -- dead under --strict (happySeq = happyDoSeq) and deleted from the
            -- compiler's parsers below, but kept in a parser that exports
            -- everything (hpc's), where its argument is an unused binder
          , ( "happyDontSeq a b = b", "happyDontSeq _ b = b" )
            -- in coerce mode nothing applies the HappyAbsSyn newtype's
            -- constructor (every accessor coerces), and an unused constructor
            -- is an error here; the template's note wants the newtype kept, so
            -- the token injector applies it, at no cost
          , ( "happyInTok x = Happy_GHC_Exts.unsafeCoerce# x", "happyInTok x = HappyAbsSyn (Happy_GHC_Exts.unsafeCoerce# x)" )
          ] )
      ]

-- | happy's coerce mode (@-c@, which Hadrian passes) binds a token's
-- payload with a one-alternative case, @case happyOutTok x of { (Pat v) ->@,
-- and closes every case of a reduction with one run of braces after the
-- action. The pattern names the token the parse table matched, so the
-- match cannot fail, but a non-exhaustive match is an error in this
-- compiler (DELETED-WARNINGS.md), so every token case on a constructor
-- pattern (a @$$@ token) gets a final @_ -> notHappyAtAll@ alternative
-- before its brace of the closing run. A token case on a bare variable
-- (a plain @$n@) and a case on a nonterminal (@happyOut<n>@, a
-- @HappyWrap<n>@ newtype) are complete and stay as they are, since a
-- catch-all after them would be a redundant match, itself an error. The
-- corpus's copies of happy-lib generate this shape themselves
-- (ProduceCode.lhs, @tokLets@).
tokenCasesCatchAll :: FilePath -> Action ()
tokenCasesCatchAll file = do
    src <- liftIO $ BS.readFile file
    liftIO $ BS.writeFile file (BS.concat (map fixBlock (blocks (BS.lines src))))
  where
    blank = BS.all (`elem` (" \t\r" :: String))
    -- a reduction is a run of non-blank lines holding a happyReduction_ line
    blocks [] = []
    blocks ls@(l : rest0) = case break blank ls of
        ([], _)     -> BS.unlines [l] : blocks rest0
        (run, rest) -> BS.unlines run : blocks rest
    fixBlock b
      | not (any (BS.pack "happyReduction_" `BS.isPrefixOf`) ls) = b
      | not (any id kinds) = b
      | otherwise = case candidates of
          [] -> error ("tokenCasesCatchAll: no run of " ++ show k
                       ++ " closing braces in a reduction of " ++ file)
          is -> let i = last is
                    -- the last case opened closes first
                    closing = BS.concat [ if partial then BS.pack "; _ -> notHappyAtAll}" else BS.pack "}"
                                        | partial <- reverse kinds ]
                in BS.concat [BS.take i b, closing, BS.drop (i + k) b]
      where
        ls = BS.lines b
        kinds = [ partial | l <- ls, Just partial <- [caseKind l] ]
        k = length kinds
        trimEnd = BS.dropWhileEnd (`elem` (" \t\r" :: String))
        -- Just True: a token case on a constructor pattern; Just False: a
        -- token case on a bare variable or a nonterminal case
        caseKind l
          | (_, rest) <- BS.breakSubstring (BS.pack "case happyOutTok ") l
          , not (BS.null rest)
          , (_, afterVar) <- BS.break (== ' ') (BS.drop (BS.length (BS.pack "case happyOutTok ")) rest)
          , BS.pack " of { " `BS.isPrefixOf` afterVar
          = let pat0 = trimEnd (BS.drop (BS.length (BS.pack " of { ")) afterVar)
                pat | BS.pack "->" `BS.isSuffixOf` pat0
                    = trimEnd (BS.take (BS.length pat0 - 2) pat0)
                    | otherwise = pat0
            in Just (not (bareVar pat))
          | BS.pack "case happyOut" `BS.isInfixOf` l
          , BS.pack " of { (HappyWrap" `BS.isInfixOf` l = Just False
          | otherwise = Nothing
        bareVar p = BS.pack "happy_var_" `BS.isPrefixOf` p
                    && BS.all (`elem` ("0123456789" :: String)) (BS.drop (BS.length (BS.pack "happy_var_")) p)
        run = BS.replicate k '}'
        candidates = [ i | i <- occurrences 0
                         , i == 0 || BS.index b (i - 1) /= '}'
                         , i + k >= BS.length b || BS.index b (i + k) /= '}' ]
        occurrences off = case BS.breakSubstring run (BS.drop off b) of
            (pre, rest) | BS.null rest -> []
                        | otherwise -> let i = off + BS.length pre in i : occurrences (i + 1)

-- | happy names every binder of the code it generates whether the code
-- uses it or not, and an unused pattern variable is an error in this
-- compiler (DELETED-WARNINGS.md). The binders that go unused depend on
-- the grammar: in coerce mode a reduction binds every stack slot
-- (@happy_x_n@) and reads only the ones its action mentions, a monadic
-- reduction binds @happyRest@ and the token @tk@ and uses the token only
-- when the action takes it, the error handler is a lambda over @tokens@,
-- @expected@ and @resume@ of which the grammar's @%error@ form decides
-- the ones passed on, @happyReturn1@ ignores its token list, and the
-- token dispatch of @happyNewToken@ binds a @$$@ payload it never looks
-- at. So each reduction and each of those lambdas is read as a whole,
-- and a binder of its head that its body never mentions becomes @_@;
-- the payload binder takes an underscore name instead, since a grammar
-- may put it on the left of an as-pattern. The corpus's copies of
-- happy-lib generate these shapes themselves (ProduceCode.lhs); the
-- template's own functions are in the table above.
wildcardUnusedBinders :: FilePath -> Action ()
wildcardUnusedBinders file = do
    src <- liftIO $ BS.readFile file
    let fixed = BS.concat (map fixBlock (blocks (BS.lines src)))
        payload = BS.pack "happy_dollar_dollar"
        renamed = BS.intercalate (BS.pack "_happy_dollar_dollar") (splitOn payload fixed)
    liftIO $ BS.writeFile file renamed
  where
    blank = BS.all (`elem` (" \t\r" :: String))
    blocks [] = []
    blocks ls@(l : rest0) = case break blank ls of
        ([], _)     -> BS.unlines [l] : blocks rest0
        (run, rest) -> BS.unlines run : blocks rest
    isIdChar c = isAlphaNum c || c == '_' || c == '\''
    wordsOf s = filter (not . BS.null) (BS.splitWith (not . isIdChar) s)
    candidate w = w `elem` map BS.pack ["happyRest", "tk", "tokens", "expected", "resume", "tks"]
                  || BS.pack "happy_x_" `BS.isPrefixOf` w
    -- replace the words of the head that the body never mentions
    wildcard hd body = BS.concat (go hd)
      where
        used = wordsOf body
        go s | BS.null s = []
             | otherwise = let (pre, rest) = BS.span (not . isIdChar) s
                               (w, rest') = BS.span isIdChar rest
                               w' | candidate w && w `notElem` used = BS.pack "_"
                                  | otherwise = w
                           in pre : w' : go rest'
    fixBlock b = case break isReduction ls of
        (pre, l : rest)
          | (hd, body) <- break isBodyStart rest, not (null body)
          -> BS.unlines (pre ++ map (`wildcard` BS.unlines body) (l : hd) ++ body)
        _ -> BS.unlines (fixLines ls)
      where
        ls = BS.lines b
        -- a reduction's block opens with its type signature; the head
        -- runs from the happyReduction_ line to the line its `=` starts
        isReduction l = BS.pack "happyReduction_" `BS.isPrefixOf` l
        isBodyStart l = BS.pack "=" `BS.isPrefixOf` BS.dropWhile (`elem` (" \t" :: String)) l
        isLambda l = any (`BS.isPrefixOf` l) [BS.pack "happyReport' = (\\", BS.pack "happyReturn1 = \\"]
        fixLines [] = []
        fixLines (l : rest)
          | isLambda l
          , (hd, body) <- BS.breakSubstring (BS.pack " -> ") l
          = BS.append (wildcard hd (BS.unlines (body : rest))) body : fixLines rest
          -- without %lexer, the end-of-input action ignores the token it
          -- is handed, and so does the end-of-input report
          | BS.pack "happyNewToken action sts stk = happyLex (\\tk -> happyDoAction " `BS.isPrefixOf` l
          , BS.pack " notHappyAtAll action sts stk) (" `BS.isInfixOf` l
          = replaceFirst (BS.pack "(\\tk -> ") (BS.pack "(\\_ -> ") l : fixLines rest
          | BS.pack "happyReport " `BS.isPrefixOf` l
          , BS.pack "# tk explist resume tks = happyReport' tks explist resume" `BS.isInfixOf` l
          = replaceFirst (BS.pack " tk explist") (BS.pack " _ explist") l : fixLines rest
          | otherwise = l : fixLines rest
        replaceFirst pat new s = case BS.breakSubstring pat s of
            (pre, rest) | BS.null rest -> s
                        | otherwise -> BS.concat [pre, new, BS.drop (BS.length pat) rest]
    splitOn pat s = case BS.breakSubstring pat s of
        (pre, rest) | BS.null rest -> [pre]
                    | otherwise -> pre : splitOn pat (BS.drop (BS.length pat) rest)

-- | happy and alex also write into every parser and lexer template
-- bindings the generated code may never use (@happyFmap1@ without a
-- monadic @fmap@, the left-context predicates of a lexer without such
-- rules), and happy's coerce mode defines a @happyOut@ accessor for every
-- nonterminal whether or not an action reads it; a top-level binding that
-- is neither exported nor used is an error in this compiler
-- (DELETED-WARNINGS.md). The template names the build reported are listed
-- per generated file, the unused accessors of a parser are found in it (a
-- @happyOutN@ named on no line but its own: the numbering follows the
-- grammar, so a fixed list broke when a @%name@ went), and their
-- declaration groups deleted: the signature, the
-- equations with their continuation lines, an INLINE pragma, or the name's
-- entry in a comma-separated signature. A changed grammar or generator
-- version shows up the same way as for the imports above.
dropUnusedTemplateBindings :: Builder -> FilePath -> Action ()
dropUnusedTemplateBindings builder file = do
    src <- liftIO $ BS.readFile file
    let ls = BS.lines src
        names = [ BS.pack n | (b, suffix, ns) <- table, b == builder, suffix `isSuffixOf` file, n <- ns ]
             ++ (if builder == Happy then unusedAccessors ls else [])
    unless (null names) $
        liftIO $ BS.writeFile file (BS.unlines (go names ls))
  where
    table =
      [ ( Happy, "compiler/build/GHC/Parser.hs"
        , happyTemplate )
      , ( Happy, "compiler/build/GHC/Cmm/Parser.hs", happyTemplate )
      , ( Alex, "compiler/build/GHC/Parser/Lexer.hs"
        , [ "alex_tab_size", "alexScan", "alexPrevCharIs", "alexPrevCharIsOneOf" ] )
      , ( Alex, "compiler/build/GHC/Cmm/Lexer.hs"
        , [ "alex_tab_size", "alexAndPred", "alexPrevCharIs", "alexPrevCharIsOneOf"
          , "alexRightContext" ] )
      , ( Alex, "compiler/build/GHC/Parser/HaddockLex.hs", [ "alex_tab_size" ] )
      , ( Alex, "compiler/build/GHC/Parser/Lexer/String.hs"
        , [ "alex_tab_size", "alexAndPred", "alexPrevCharIs", "alexPrevCharMatches"
          , "alexPrevCharIsOneOf" ] )
      , ( Alex, "Cabal-syntax/build/Distribution/Fields/Lexer.hs", [ "alex_tab_size" ] )
      ]
    happyTemplate = [ "happyCatchStates", "happy_n_nonterms", "happyFmap1", "happyMonad2Reduce"
                    , "happyDontSeq" ]
    isIdChar c = isAlphaNum c || c == '_' || c == '\''
    firstWord = BS.takeWhile isIdChar
    isAccessor n = BS.pack "happyOut" `BS.isPrefixOf` n && BS.length n > 8 && BS.all isDigit (BS.drop 8 n)
    unusedAccessors ls =
      let defined = Set.fromList [ w | l <- ls, let w = firstWord l, isAccessor w ]
          ownLine l = firstWord l `Set.member` defined || BS.pack "{-# INLINE happyOut" `BS.isPrefixOf` l
          used = Set.fromList [ w | l <- ls, not (ownLine l), w <- BS.splitWith (not . isIdChar) l, isAccessor w ]
      in Set.toList (defined `Set.difference` used)
    pragmasOf n = [ BS.concat [BS.pack "{-# ", p, BS.pack " ", n, BS.pack " #-}"] | p <- map BS.pack ["INLINE", "NOINLINE", "INLINABLE"] ]
    continuation l = BS.take 1 l `elem` [BS.pack " ", BS.pack "\t"]
    strip = BS.dropWhile (== ' ') . BS.dropWhileEnd (== ' ')
    go _ [] = []
    go names (l : rest)
      -- a comma-separated signature loses the name's entry
      | (sig, ty) <- BS.breakSubstring (BS.pack " :: ") l, not (BS.null ty), BS.elem ',' sig
      , parts <- map strip (BS.split ',' sig), all (BS.all isIdChar) parts, any (`elem` names) parts
      = let kept = filter (`notElem` names) parts
        in if null kept then go names rest
           else BS.append (BS.intercalate (BS.pack ", ") kept) ty : go names rest
      -- the name's own lines, with their continuation lines
      | firstWord l `elem` names || l `elem` concatMap pragmasOf names
      = go names (dropWhile continuation rest)
      | otherwise = l : go names rest

generatePackageCode :: Context -> Rules ()
generatePackageCode context@(Context stage pkg _ _) = do
    root <- buildRootRules
    let dir         = buildDir context
        generated f = (root -/- dir -/- "**/*.hs") ?== f && not ("//autogen/*" ?== f)
        go gen file = generate file context gen
    generated ?> \file -> do
        let unpack = fromMaybe . error $ "No generator for " ++ file ++ "."
        (src, builder) <- unpack <$> findGenerator context file
        -- Make sure we have configured the package before running the builder
        pkg_setup <- pkgSetupConfigFile context
        need [src, pkg_setup]
        build $ target context builder [src] [file]
        when (builder == Happy) $ dropRemovedPragmas file
        when (builder == Happy) $ tokenCasesCatchAll file
        when (builder == Happy) $ wildcardUnusedBinders file
        when (builder == Happy || builder == Alex) $ dropUnusedTemplateImports builder file
        when (builder == Happy || builder == Alex) $ dropUnusedTemplateBindings builder file
        let boot = src -<.> "hs-boot"
        whenM (doesFileExist boot) $ do
            let target = file -<.> "hs-boot"
            copyFile boot target
            produces [target]

    priority 2.0 $ do
        when (pkg == compiler) $ do
            root -/- "**" -/- dir -/- "GHC/Platform/Constants.hs" %> genPlatformConstantsType context
            root -/- "**" -/- dir -/- "GHC/Settings/Config.hs" %> go generateConfigHs
            root -/- "**" -/- dir -/- "*.hs-incl" %> genPrimopCode context
        when (pkg == ghcInternal) $ do
            root -/- "**" -/- dir -/- "GHC/Internal/PrimopWrappers.hs" %> genPrimopCode context
        when (pkg == ghcBoot) $ do
            root -/- "**" -/- dir -/- "GHC/Version.hs" %> go generateVersionHs
            root -/- "**" -/- dir -/- "GHC/Platform/Host.hs" %> go generatePlatformHostHs

    when (pkg == compiler) $ do
        root -/- primopsTxt stage %> \file -> do
            need $ [primopsSource]
            build $ target context (HsCpp stage) [primopsSource] [file]

    when (pkg == ghci) $ do
        root -/- "**" -/- dir -/- "LibcSymbols.h" %> genLibcSymbols context

    when (pkg == rts) $ do
        root -/- "**" -/- dir -/- "cmm/AutoApply.cmm" %> \file -> do
            -- See Note [How genapply gets target info] for details
            path <- buildPath context
            let h = path -/- "include/DerivedConstants.h"
            need [h]
            build $ target context (GenApply Nothing) [h] [file]
        root -/- "**" -/- dir -/- "cmm/AutoApply_V16.cmm" %> \file -> do
            path <- buildPath context
            let h = path -/- "include/DerivedConstants.h"
            need [h]
            build $ target context (GenApply (Just 16)) [h] [file]
        root -/- "**" -/- dir -/- "cmm/AutoApply_V32.cmm" %> \file -> do
            path <- buildPath context
            let h = path -/- "include/DerivedConstants.h"
            need [h]
            build $ target context (GenApply (Just 32)) [h] [file]
        root -/- "**" -/- dir -/- "cmm/AutoApply_V64.cmm" %> \file -> do
            path <- buildPath context
            let h = path -/- "include/DerivedConstants.h"
            need [h]
            build $ target context (GenApply (Just 64)) [h] [file]
        root -/- "**" -/- dir -/- "include/ghcautoconf.h" %> \_ ->
            need . pure =<< pkgSetupConfigFile context
        root -/- "**" -/- dir -/- "include/ghcplatform.h" %> \_ ->
            need . pure =<< pkgSetupConfigFile context
        root -/- "**" -/- dir -/- "include/DerivedConstants.h" %> genPlatformConstantsHeader context
        root -/- "**" -/- dir -/- "include/rts/EventLogConstants.h" %> genEventTypes "--event-types-defines"
        root -/- "**" -/- dir -/- "include/rts/EventTypes.h" %> genEventTypes "--event-types-array"

-- | List the global symbols of the target's libc.a. See
-- Note [The C library of a static interpreter] in
-- libraries/ghci/cbits/LibcSymbols.c.
genLibcSymbols :: Context -> FilePath -> Action ()
genLibcSymbols context file = do
    trackGenerate
    cc      <- exeSpawnPath =<< builderPath (Target.Cc CompileC (Context.stage context))
    objdump <- exeSpawnPath =<< builderPath Objdump
    Stdout libc  <- cmdExe cc ["-print-file-name=libc.a"]
    Stdout table <- cmdExe objdump ["-t", concat (lines libc)]
    let mentions = mapMaybe parse (lines table)
        -- A name can be hidden where it is used and not where it is defined.
        hidden   = Set.fromList [ name | (name, _, True, _) <- mentions ]
        defined  = Map.fromListWith (||)
                     [ (name, object) | (name, True, _, object) <- mentions ]
        line (n, (name, object)) = "SYM(" ++ intercalate ", "
            [ show n, show name
            , if name `Set.member` hidden then "OPTIONAL" else "REQUIRED"
            , if object then "DATA" else "CODE" ] ++ ")"
    when (Map.null defined) $
        error $ "No symbols found in " ++ quote (concat (lines libc))
    writeFileChanged file . unlines . map line $
        zip [0 :: Int ..] (Map.toAscList defined)
    putSuccess $ "| Successfully generated " ++ file ++ "."
  where
    trackGenerate = need [sourcePath -/- "Rules/Generate.hs"]

    -- A line of @objdump -t@: the value, seven columns of flags, the section, a
    -- tab, the size, the visibility if it is not the default one, the name.
    parse :: String -> Maybe (String, Bool, Bool, Bool)
    parse l
      | (left, '\t' : right)     <- break (== '\t') l
      , (_, ' ' : rest)          <- break (== ' ') left
      , (flags, ' ' : section)   <- splitAt 7 rest
      , (_size : visibility, name) <- fromMaybe ([], "") (unsnoc (words right))
      , any (`elem` "guw") (take 2 flags) || section == "*UND*"
      = Just ( name, section /= "*UND*"
             , any (`elem` [".hidden", ".internal"]) visibility
             , 'O' `elem` flags )
      | otherwise = Nothing

genEventTypes :: String -> FilePath -> Action ()
genEventTypes flag file = do
    need ["rts" -/- "gen_event_types.py"]
    runBuilder Python
      ["rts" -/- "gen_event_types.py", flag, file]
      [] []

genPrimopCode :: Context -> FilePath -> Action ()
genPrimopCode context@(Context stage _pkg _ _) file = do
    root <- buildRoot
    need [root -/- primopsTxt stage]
    build $ target context GenPrimopCode [root -/- primopsTxt stage] [file]

genPlatformConstantsType :: Context -> FilePath -> Action ()
genPlatformConstantsType context file = do
    withTempDir $ \tmpdir ->
      build $ target context DeriveConstants [] [file,tmpdir]

genPlatformConstantsHeader :: Context -> FilePath -> Action ()
genPlatformConstantsHeader context file = do
    -- N.B. deriveConstants needs to compile programs which #include
    -- PosixSource.h, which #include's ghcplatform.h. Fixes #18290.
    let prefix = takeDirectory file
    need
        [ prefix -/- "ghcplatform.h"
        , prefix -/- "ghcautoconf.h"
        ]
    withTempDir $ \tmpdir -> build $
        target context DeriveConstants [] [file, tmpdir]

copyRules :: Rules ()
copyRules = do
    root <- buildRootRules
    forM_ allStages $ \stage -> do
        let prefix = root -/- stageString stage -/- "lib"

            infixl 1 <~
            pattern <~ mdir = pattern %> \file -> do
                dir <- mdir
                copyFile (dir -/- makeRelative prefix file) file

        prefix -/- "ghc-usage.txt"     <~ return "driver"
        prefix -/- "ghci-usage.txt"    <~ return "driver"
        prefix -/- "llvm-targets"      <~ return "."
        prefix -/- "llvm-passes"       <~ return "."
        prefix -/- "ghc-interp.js"     <~ return "."
        prefix -/- "template-hsc.h" <~ return (pkgPath hsc2hs -/- "data")

        prefix -/- "dyld.mjs" %> \file -> do
            copyFile ("utils/jsffi" -/- makeRelative prefix file) file
            makeExecutable file

        prefix -/- "post-link.mjs" %> \file -> do
            copyFile ("utils/jsffi" -/- makeRelative prefix file) file
            makeExecutable file

        prefix -/- "prelude.mjs"       <~ pure "utils/jsffi"

        prefix -/- "html/**"           <~ return "utils/haddock/haddock-api/resources"
        prefix -/- "latex/**"          <~ return "utils/haddock/haddock-api/resources"


generateRules :: Rules ()
generateRules = do
    root <- buildRootRules

    (root -/- "ghc-stage1") <~+ ghcWrapper Stage1
    (root -/- "ghc-stage2") <~+ ghcWrapper Stage2
    (root -/- "ghc-stage3") <~+ ghcWrapper Stage3

    forM_ allStages $ \stage -> do
        let prefix = root -/- stageString stage -/- "lib"
            -- For the finalStage, we generate settings for that stage. For
            -- others we look at the next stage. Why? Because cross-compilers
            -- require libs from the successor stage, otherwise they are
            -- compiled for the host and not the target.
            stage' = if stage /= finalStage then succStage stage else stage
            go gen file = generate file (semiEmptyTarget stage') gen
        (prefix -/- "settings") %> \out -> do
            let get_pkg_db stg = packageDbPath (PackageDbLoc stg Final)
            -- For cross, LibDir points to stage' lib dir, so pkgDb must also
            -- be relative to stage' lib dir.
            isCross <- crossStage stage
            let libStage = case stage of
                    Stage0 {} -> Stage1
                    _         -> if isCross then stage' else stage
            pkgDb <- get_pkg_db libStage
            -- addTrailingPathSeparator needed: makeRelativeNoSysLink uses
            -- splitPath where "lib" and "lib/" are distinct components.
            let libTopDir = addTrailingPathSeparator $
                    if isCross
                      then root -/- stageString stage' -/- "lib"
                      else prefix
                relPkgDb = makeRelativeNoSysLink libTopDir pkgDb
            go (generateSettings libStage out True relPkgDb) out
        (prefix -/- "targets" -/- "default.target") %> \out -> go (show <$> expr (targetStage (succStage stage))) out

  where
    file <~+ gen = file %> \out -> generate out emptyTarget gen >> makeExecutable out

-- TODO: Use the Types, Luke! (drop partial function)
-- We sometimes need to evaluate expressions that do not require knowing all
-- information about the context. In this case, we don't want to know anything.
semiEmptyTarget :: Stage -> Context
semiEmptyTarget stage = vanillaContext stage
  (error "Rules.Generate.emptyTarget: unknown package")

emptyTarget :: Context
emptyTarget = vanillaContext (error "Rules.Generate.emptyTarget: unknown stage")
                             (error "Rules.Generate.emptyTarget: unknown package")

-- | A set of interpolation variable substitutions.
newtype Interpolations = Interpolations (Action [(String, String)])

instance Semigroup Interpolations where
    Interpolations m <> Interpolations n = Interpolations ((++) <$> m <*> n)

instance Monoid Interpolations where
    mempty = Interpolations $ return []

-- | @interpolateVar var value@ is an interpolation which replaces @\@var\@@
-- with the result of @value@.
interpolateVar :: String -> Action String -> Interpolations
interpolateVar var value = Interpolations $ do
    val <- value
    return [(var, val)]

runInterpolations :: Interpolations -> String -> Action String
runInterpolations (Interpolations mk_substs) input = do
    substs <- mk_substs
    let subst :: String -> String
        subst = foldr (.) id [replace ("@"++k++"@") v | (k,v) <- substs]
    return (subst input)

-- | Interpolate the given variable with the value of the given 'Setting'.
interpolateSetting :: String -> ProjectSetting -> Interpolations
interpolateSetting name settng = interpolateVar name $ setting settng

-- | Interpolate the @ProjectVersion@, @ProjectVersionMunged@, and @ProjectVersionForLib@ variables.
projectVersion :: Interpolations
projectVersion = mconcat
    [ interpolateSetting "ProjectVersion" ProjectVersion
    , interpolateSetting "ProjectVersionMunged" ProjectVersionMunged
    , interpolateSetting "ProjectVersionForLib" ProjectVersionForLib
    ]

packageVersions :: Interpolations
packageVersions = foldMap f [ base, ghcPrim, compiler, ghc, cabal, templateHaskell, ghcCompact, array ]
  where
    f :: Package -> Interpolations
    f pkg = interpolateVar var $ version <$> readPackageData pkg
      where var = "LIBRARY_" <> escapedPkgName pkg <> "_VERSION"

-- We don't want to use the hash in the html documentation because it
-- makes it harder for non-boot packages to link to boot packages, see #26635
packageIds :: Interpolations
packageIds =
    foldMap f [ base, ghcPrim, compiler, ghc, cabal, templateHaskell, ghcCompact, array ]
  where
    f :: Package -> Interpolations
    f pkg = interpolateVar var $ pkgSimpleIdentifier pkg
      where var = "LIBRARY_" <> escapedPkgName pkg <> "_ID"

escapedPkgName :: Package -> String
escapedPkgName = map f . pkgName
  where
    f '-'   = '_'
    f other = other

templateRuleFrom :: FilePath -> FilePath -> Interpolations -> Rules ()
templateRuleFrom inPath outPath interps = do
    outPath %> \_ -> do
        s <- readFile' inPath
        result <- runInterpolations interps s
        writeFileAtomic outPath result
        putSuccess ("| Successfully generated " ++ outPath ++ " from its template")

templateRule :: FilePath -> Interpolations -> Rules ()
templateRule outPath =
  templateRuleFrom (outPath <.> "in") outPath

templateRules :: Rules ()
templateRules = do
  templateRule "compiler/ghc.cabal" $ projectVersion
  templateRule "driver/ghci/ghci-wrapper.cabal" $ projectVersion
  templateRule "ghc/ghc-bin.cabal" $ projectVersion
  templateRule "utils/remote-iserv/remote-iserv.cabal" $ projectVersion
  templateRule "utils/runghc/runghc.cabal" $ projectVersion
  templateRule "libraries/ghc-boot/ghc-boot.cabal" $ projectVersion
  templateRule "libraries/ghc-boot-th/ghc-boot-th.cabal" $ mconcat
    [ projectVersion
    , interpolateVar "Suffix" $ pure ""
    , interpolateVar "SourceRoot" $ pure "."
    ]
  templateRuleFrom "libraries/ghc-boot-th/ghc-boot-th.cabal.in"
                   "libraries/ghc-boot-th-next/ghc-boot-th-next.cabal" $ mconcat
    [ projectVersion
    , interpolateVar "Suffix" $ pure "-next"
    , interpolateVar "SourceRoot" $ pure "../ghc-boot-th"
    ]
  templateRule "libraries/ghci/ghci.cabal" $ projectVersion
  templateRule "libraries/ghc-heap/ghc-heap.cabal" $ projectVersion
  templateRule "libraries/ghc-internal/ghc-internal.cabal" $ projectVersion
  templateRule "libraries/ghc-experimental/ghc-experimental.cabal" $ projectVersion
  templateRule "libraries/base/base.cabal" $ projectVersion
  templateRule "utils/ghc-pkg/ghc-pkg.cabal" $ projectVersion
  templateRule "libraries/template-haskell/template-haskell.cabal" $ mconcat
    [ projectVersion
    ]
  templateRule "libraries/prologue.txt" $ packageVersions
  templateRule "rts/include/ghcversion.h" $ mconcat
    [ interpolateSetting "ProjectVersionInt" ProjectVersionInt
    , interpolateSetting "ProjectVersion" ProjectVersion
    , interpolateSetting "ProjectPatchLevel1" ProjectPatchLevel1
    , interpolateSetting "ProjectPatchLevel2" ProjectPatchLevel2
    ]
  templateRule "docs/index.html" $ packageIds
  templateRule "docs/users_guide/ghc_config.py" $ mconcat
    [ projectVersion
    , packageIds
    , interpolateSetting "LlvmMinVersion" LlvmMinVersion
    , interpolateSetting "LlvmMaxVersion" LlvmMaxVersion
    ]
  templateRule "compiler/GHC/CmmToLlvm/Version/Bounds.hs" $ mconcat
    [ interpolateVar "LlvmMinVersion" $ replaceEq '.' ',' <$> setting LlvmMinVersion
    , interpolateVar "LlvmMaxVersion" $ replaceEq '.' ',' <$> setting LlvmMaxVersion
    ]
  bindistRules

bindistRules :: Rules ()
bindistRules = do
  templateRule ("mk" -/- "project.mk") $ mconcat
    [ interpolateSetting "ProjectName" ProjectName
    , interpolateSetting "ProjectVersion" ProjectVersion
    , interpolateSetting "ProjectVersionInt" ProjectVersionInt
    , interpolateSetting "ProjectPatchLevel" ProjectPatchLevel
    , interpolateSetting "ProjectPatchLevel1" ProjectPatchLevel1
    , interpolateSetting "ProjectPatchLevel2" ProjectPatchLevel2
    , interpolateSetting "ProjectGitCommitId" ProjectGitCommitId

    , interpolateVar "HostOS_CPP" $ fmap cppify $ interp $ queryHost queryOS

    , interpolateVar "TargetPlatform" $ getTarget targetPlatformTriple
    , interpolateVar "TargetPlatform_CPP" $ cppify <$> getTarget targetPlatformTriple
    , interpolateVar "TargetArch_CPP" $ cppify <$> getTarget queryArch
    , interpolateVar "TargetOS_CPP" $ cppify <$> getTarget queryOS
    , interpolateVar "LLVMTarget" $ getTarget tgtLlvmTarget
    ]
  templateRule ("distrib" -/- "configure.ac") $ mconcat
    [ interpolateSetting "ConfiguredEmsdkVersion" EmsdkVersion
    , interpolateVar "CrossCompilePrefix" $ do
        crossCompiling <- interp $ getFlag CrossCompiling
        tpf <- setting TargetPlatformFull
        pure $ if crossCompiling then tpf <> "-" else ""
    , interpolateVar "LeadingUnderscore" $ yesNo <$> getTarget tgtSymbolsHaveLeadingUnderscore
    , interpolateSetting "LlvmMaxVersion" LlvmMaxVersion
    , interpolateSetting "LlvmMinVersion" LlvmMinVersion
    , interpolateVar "LlvmTarget" $ getTarget tgtLlvmTarget
    , interpolateSetting "ProjectVersion" ProjectVersion
    , interpolateVar "EnableDistroToolchain" $ interp (staged (lookupStageBuildConfig "settings-use-distro-mingw"))
    , interpolateVar "TablesNextToCode" $ yesNo <$> getTarget tgtTablesNextToCode
    , interpolateVar "TargetHasLibm" $ yesNo <$> getTarget tgtHasLibm
    , interpolateVar "TargetPlatform" $ getTarget targetPlatformTriple
    , interpolateVar "BuildPlatform"  $ interp $ queryBuild targetPlatformTriple
    , interpolateVar "HostPlatform"   $ interp $ queryHost targetPlatformTriple
    , interpolateVar "TargetWordBigEndian" $ getTarget isBigEndian
    , interpolateVar "TargetWordSize" $ getTarget wordSize
    , interpolateVar "Unregisterised" $ yesNo <$> getTarget tgtUnregisterised
    , interpolateVar "UseLibdw" $ fmap yesNo $ interp $ staged (fmap (isJust . tgtRTSWithLibdw) . targetStage)
    , interpolateVar "UseLibffiForAdjustors" $ yesNo <$> getTarget tgtUseLibffiForAdjustors
    , interpolateVar "BaseUnitId" $ bindistUnitId base
    , interpolateVar "GhcUnitId" $ bindistUnitId compiler
    , interpolateVar "GhcInternalUnitId" $ bindistUnitId ghcInternal
    , interpolateVar "GhcWithSMP" $ yesNo <$> targetSupportsSMP Stage2
    , interpolateVar "TargetPlatformFull" (setting TargetPlatformFull)
    , interpolateVar "BuildPlatformFull" (setting BuildPlatformFull)
    , interpolateVar "HostPlatformFull"  (setting HostPlatformFull)
    ]
  where
    interp = interpretInContext (semiEmptyTarget Stage2)
    getTarget = interp . queryTarget Stage2
    bindistUnitId pkg = do
      stage <- library_stage <$> implicitBindistConfig
      pkgUnitId stage pkg

-- | Given a 'String' replace characters '.' and '-' by underscores ('_') so that
-- the resulting 'String' is a valid C preprocessor identifier.
cppify :: String -> String
cppify = replaceEq '-' '_' . replaceEq '.' '_'


-- Generators

-- | GHC wrapper scripts used for passing the path to the right package database
-- when invoking in-tree GHC executables.
ghcWrapper :: Stage -> Expr String
ghcWrapper (Stage0 {}) = error "Stage0 GHC does not require a wrapper script to run."
ghcWrapper stage  = do
    ghcPath <- expr $ (</>) <$> topDirectory
                            <*> programPath (vanillaContext (predStage stage) ghc)
    return $ unwords $ map show $ [ ghcPath ]
                               ++ [ "$@" ]

-- | Generate settings file, optionally including @LibDir@.
--
-- @rel_pkg_db@: package DB path relative to the lib dir (e.g.
-- "package.conf.d"). Callers supply the correct relative path. For bindists
-- the layout is known statically; for in-tree builds callers compute it. For
-- bindists, we omit @LibDir@ so it defaults to @topDir@ at runtime.
--
-- @libraryStage@: the stage containing the target package database.
generateSettings :: Stage -> FilePath -> Bool -> FilePath -> Expr String
generateSettings libraryStage settingsFile includeLibDir rel_pkg_db = do
    ctx <- getContext
    stage <- getStage

    -- These are the units supplied in the target package database, which can
    -- differ from the host units linked into a cross compiler.
    base_unit_id <- expr $ pkgUnitId libraryStage base
    ghc_unit_id <- expr $ pkgUnitId libraryStage compiler
    ghc_internal_unit_id <- expr $ pkgUnitId libraryStage ghcInternal

    -- For cross compilers, LibDir points to the succeeding stage's lib dir
    -- (which contains the target architecture's libraries). For non-cross,
    -- it points to the preceding stage's lib dir as usual.
    let compilerStage = predStage stage  -- the GHC that builds packages in this stage
    isCrossLibDir <- expr $ crossStage compilerStage
    let stage_dir_stage = if isCrossLibDir then stage else compilerStage

    -- addTrailingPathSeparator is needed because makeRelativeNoSysLink uses
    -- splitPath internally, where "lib" and "lib/" are distinct components.
    lib_topDir :: FilePath <- expr $ addTrailingPathSeparator <$> stageLibPath stage_dir_stage
    let rel_lib_topDir = makeRelativeNoSysLink (dropFileName settingsFile) lib_topDir

    settings <- traverse sequence $
          [ ("unlit command", ("$topdir/../bin/" <>) <$> expr (programName (ctx { Context.package = unlit, Context.stage = compilerStage })))
          , ("Use interpreter", expr $ yesNo <$> ghcWithInterpreter compilerStage)
          -- Hard-coded as Cabal queries these to determine way support and we
          -- need to always advertise all ways when bootstrapping.
          -- The settings file is generated at install time when installing a bindist.
          , ("RTS ways", unwords . map show . Set.toList <$> getRtsWays)
          , ("Relative Global Package DB", pure rel_pkg_db)
          , ("base unit-id", pure base_unit_id)
          , ("Project Unit Id", pure ghc_unit_id)
          , ("ghc-internal Unit Id", pure ghc_internal_unit_id)
          ]
          ++ ([("LibDir", pure rel_lib_topDir) | includeLibDir])
    let showTuple (k, v) = "(" ++ show k ++ ", " ++ show v ++ ")"
    pure $ case settings of
        [] -> "[]"
        s : ss -> unlines $
            ("[" ++ showTuple s)
            : ((\s' -> "," ++ showTuple s') <$> ss)
            ++ ["]"]

isBigEndian, wordSize :: Toolchain.Target -> String
isBigEndian = yesNo . (\case BigEndian -> True; LittleEndian -> False) . tgtEndianness
wordSize    = show . wordSize2Bytes . tgtWordSize

-- | Generate @Config.hs@ files.
generateConfigHs :: Expr String
generateConfigHs = do
    stage <- getStage
    let chooseSetting x y = case stage of { Stage0 {} -> x; _ -> y }
    let queryTarget f = f <$> expr (targetStage stage)
    -- Not right for stage3
    buildPlatform <- chooseSetting (queryBuild targetPlatformTriple) (queryHost targetPlatformTriple)
    hostPlatform <- queryTarget targetPlatformTriple
    trackGenerateHs
    cProjectName        <- getSetting ProjectName
    cBooterVersion      <- getSetting GhcVersion
    -- We now give a unit-id with a version and a hash to ghc.
    -- See Note [GHC's Unit Id] in GHC.Unit.Types
    --
    -- It's crucial that the unit-id matches the unit-key -- ghc is no longer
    -- part of the WireMap, so we don't to go back and forth between the
    -- unit-id and the unit-key -- we take care that they are the same by using
    -- 'pkgUnitId' on 'compiler' (the ghc-library package) to create the
    -- unit-id in both situations.
    cProjectUnitId <- expr . (`pkgUnitId` compiler) =<< getStage

    return $ unlines
        [ "module GHC.Settings.Config"
        , "  ( module GHC.Version"
        , "  , cBuildPlatformString"
        , "  , cHostPlatformString"
        , "  , cProjectName"
        , "  , cBooterVersion"
        , "  , cStage"
        , "  , cProjectUnitId"
        , "  ) where"
        , ""
        , "import GHC.Prelude.Basic"
        , ""
        , "import GHC.Version"
        , ""
        , "cBuildPlatformString :: String"
        , "cBuildPlatformString = " ++ show buildPlatform
        , ""
        , "cHostPlatformString :: String"
        , "cHostPlatformString = " ++ show hostPlatform
        , ""
        , "cProjectName          :: String"
        , "cProjectName          = " ++ show cProjectName
        , ""
        , "cBooterVersion        :: String"
        , "cBooterVersion        = " ++ show cBooterVersion
        , ""
        , "cStage                :: String"
        , "cStage                = show (" ++ stageString stage ++ " :: Int)"
        , ""
        , "cProjectUnitId :: String"
        , "cProjectUnitId = " ++ show cProjectUnitId
        ]
  where
    stageString (Stage0 InTreeLibs) = "1"
    stageString Stage1 = "2"
    stageString Stage2 = "3"
    stageString Stage3 = "4"
    stageString (Stage0 GlobalLibs) = error "stageString: StageBoot"


-- | Generate @Version.hs@ files.
generateVersionHs :: Expr String
generateVersionHs = do
    trackGenerateHs
    cProjectGitCommitId <- getSetting ProjectGitCommitId
    cProjectVersion     <- getSetting ProjectVersion
    cProjectVersionInt  <- getSetting ProjectVersionInt
    cProjectPatchLevel  <- getSetting ProjectPatchLevel
    cProjectPatchLevel1 <- getSetting ProjectPatchLevel1
    cProjectPatchLevel2 <- getSetting ProjectPatchLevel2

    return $ unlines
        [ "module GHC.Version where"
        , ""
        , "import Prelude -- See Note [Why do we import Prelude here?]"
        , ""
        , "cProjectGitCommitId   :: String"
        , "cProjectGitCommitId   = " ++ show cProjectGitCommitId
        , ""
        , "cProjectVersion       :: String"
        , "cProjectVersion       = " ++ show cProjectVersion
        , ""
        , "cProjectVersionInt    :: String"
        , "cProjectVersionInt    = " ++ show cProjectVersionInt
        , ""
        , "cProjectPatchLevel    :: String"
        , "cProjectPatchLevel    = " ++ show cProjectPatchLevel
        , ""
        , "cProjectPatchLevel1   :: String"
        , "cProjectPatchLevel1   = " ++ show cProjectPatchLevel1
        , ""
        , "cProjectPatchLevel2   :: String"
        , "cProjectPatchLevel2   = " ++ show cProjectPatchLevel2
        ]

-- | Generate @Platform/Host.hs@ files.
generatePlatformHostHs :: Expr String
generatePlatformHostHs = do
    trackGenerateHs
    stage <- getStage
    let chooseHostQuery = case stage of
            Stage0 {} -> queryHost
            _         -> queryTarget stage
    cHostPlatformArch <- chooseHostQuery (archOS_arch . tgtArchOs)
    cHostPlatformOS   <- chooseHostQuery (archOS_OS . tgtArchOs)
    return $ unlines
        [ "module GHC.Platform.Host where"
        , ""
        , "import GHC.Platform.ArchOS"
        , ""
        , "hostPlatformArch :: Arch"
        , "hostPlatformArch = " ++ show cHostPlatformArch
        , ""
        , "hostPlatformOS   :: OS"
        , "hostPlatformOS   = " ++ show cHostPlatformOS
        , ""
        , "hostPlatformArchOS :: ArchOS"
        , "hostPlatformArchOS = ArchOS hostPlatformArch hostPlatformOS"
        ]
