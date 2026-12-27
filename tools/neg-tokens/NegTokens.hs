-- Classifies every minus sign of Haskell sources by what LexicalNegation,
-- hard-coded on, would make of it (2026-12-26). It needs a `ghc` package that
-- still has the extension, which this fork's no longer does: compile it with
-- the bootstrap compiler, inside `nix develop`,
--   ghc -package ghc -package containers -O1 -XGHC2024 -outputdir OBJ \
--       -o NEG_TOKENS tools/neg-tokens/NegTokens.hs
-- (GHC 9.14.1 gives the same SITE, EDIT and FILE rows; its CHECK rows may say
-- astdiff where the fork's own compiler before the removal said same).
-- Reads paths on stdin and writes one TSV line per site, per file summary and
-- per check:
--   SITE   path line col class detail source-line
--   FILE   path sites unary-minuses negated-literals exts
--   LEX    path line message            (no extension set lexes the file)
--   CHECK  path same|astdiff|parsefail|skip-cpp|skip-parse
--   EDIT   path line col ins TEXT | del COUNT   (rewrite.rb applies these)
--   HAND   path line col reason                 (a site with no edit)
-- The edits keep the meaning Haskell 2010 gives the minus: `f -x` becomes
-- `f - x`; a unary minus moves against its operand, and what it negated goes
-- into parentheses when that is an application, or a term whose first
-- operator binds tighter than the minus and is neither `*` nor `/`.
-- Classes, for a minus that the extension reads otherwise:
--   arg      an operand, then a prefix minus: `f -x` is f - x, would be f (-x)
--   section  `(- x)`: the negation of x, would be a right section
--   loose    any other unary minus followed by a space: a parse error
--   app      `-f x` is -(f x), would be (-f) x
--   op       `-x ^ y` is -(x ^ y), would be (-x) ^ y; detail is the operator
--            (every operator is listed; its fixity decides whether it binds
--            tighter than the minus, precedence 6)
-- The tokens are GHC's own, lexed twice, so CPP directives are blanked and
-- the code of every branch is read. CHECK parses a file without directives
-- both ways and compares the trees with negated literals normalised: a file
-- without an arg, section, loose or app site must be `same`. (An op site
-- does not show there: fixities are resolved by the renamer.)
module Main (main) where

import Prelude
import Control.Exception (SomeException, evaluate, try)
import Control.Monad (forM_, unless)
import Data.Char (isAlpha, isDigit, isSpace)
import Data.Data (Data, gmapT)
import Data.List (find, intercalate, isPrefixOf, isSuffixOf)
import qualified Data.Map.Strict as M
import Data.Maybe (fromMaybe, listToMaybe)
import Data.Typeable (Typeable, cast)
import System.IO
import GHC.Data.EnumSet (EnumSet)
import qualified GHC.Data.EnumSet as EnumSet
import GHC.Data.FastString (fsLit, unpackFS)
import GHC.Data.StringBuffer (StringBuffer, stringToStringBuffer)
import GHC.Driver.DynFlags (languageExtensions)
import GHC.Driver.Session (xFlags, flagSpecName, flagSpecFlag)
import GHC.Hs
import GHC.Hs.Dump
import qualified GHC.LanguageExtensions as LangExt
import GHC.Parser (parseModuleNoHaddock)
import GHC.Parser.Lexer
import GHC.Types.SourceText
import GHC.Types.SrcLoc
import GHC.Utils.Error (emptyDiagOpts)
import GHC.Utils.Outputable (defaultSDocContext, renderWithContext)

type Exts = EnumSet LangExt.Extension
data Tok = Tok { tLine :: !Int, tCol :: !Int, tELine :: !Int, tECol :: !Int, tTok :: Token }

main :: IO ()
main = do
  hSetBuffering stdout LineBuffering
  hSetEncoding stdout utf8
  paths <- lines <$> getContents
  forM_ paths $ \p -> do
    r <- try (oneFile p) :: IO (Either SomeException ())
    case r of
      Left e -> putStrLn (intercalate "\t" ["LEX", p, "0", "exception " ++ takeWhile (/= '\n') (show e)])
      Right () -> pure ()

oneFile :: FilePath -> IO ()
oneFile p = do
  h <- openFile p ReadMode
  enc <- mkTextEncoding "UTF-8//ROUNDTRIP"
  hSetEncoding h enc
  raw <- hGetContents h
  _ <- evaluate (length raw)
  hClose h
  let (hadCpp, body) = prepare p raw
      srcLines = M.fromList (zip [1 :: Int ..] (lines raw))
      buf = stringToStringBuffer body
      base = pragmaExts raw
      tries = [ foldl' toggle base ts | ts <- toggles ]
      lexed = [ (es, ts) | es <- tries, Right ts <- [lexAll es buf] ]
  case listToMaybe lexed of
    Nothing -> case lexAll base buf of
      Left (l, _) -> putStrLn (intercalate "\t" ["LEX", p, show l, "no extension set lexes it"])
      Right _ -> pure ()
    Just (es, toks) -> do
      let onToks = either snd id (lexAll (EnumSet.insert LangExt.LexicalNegation es) buf)
          prefixAt = M.fromList [ ((tLine t, tCol t), ()) | t <- onToks, isPrefixTok (tTok t) ]
          sites = classify prefixAt toks
          bad = [ s | s@(_, _, c, _) <- sites, c `notElem` ["neg", "neglit"] ]
          count c = length [ () | (_, _, c', _) <- sites, c == c' ]
      forM_ bad $ \(l, c, k, d) ->
        putStrLn (intercalate "\t" ["SITE", p, show l, show c, k, d, trim (M.findWithDefault "" l srcLines)])
      mapM_ (putEdit p) (editsOf prefixAt toks)
      let opSites = [ () | (_, _, "op", _) <- sites ]
      putStrLn (intercalate "\t" ["FILE", p, show (length bad), show (length sites), show (count "neglit"), show (length opSites)])
      unless (null sites) $ putStrLn (intercalate "\t" ["CHECK", p, check hadCpp es buf])

-- the extension sets tried in turn: the file's own, then with syntax a cabal
-- file or a test's flags may have turned on
toggles :: [[LangExt.Extension]]
toggles =
  [ [], [LangExt.TemplateHaskellQuotes], [LangExt.QuasiQuotes], [LangExt.UnboxedTuples]
  , [LangExt.TemplateHaskellQuotes, LangExt.QuasiQuotes]
  , [LangExt.UnboxedTuples, LangExt.TemplateHaskellQuotes, LangExt.QuasiQuotes] ]

toggle :: Exts -> LangExt.Extension -> Exts
toggle es LangExt.TemplateHaskellQuotes = EnumSet.insert LangExt.TemplateHaskell (EnumSet.insert LangExt.TemplateHaskellQuotes es)
toggle es e = EnumSet.insert e es

pragmaExts :: String -> Exts
pragmaExts raw = foldl' step start names
  where
    start = EnumSet.fromList (LangExt.MagicHash : languageExtensions Nothing)
    names = go raw
    go s = case dropTo "{-#" s of
      Nothing -> []
      Just r ->
        let (w, rest) = span isAlpha (dropWhile isSpace r)
            (inside, after) = breakOn "#-}" (dropWhile (\c -> isAlpha c || c == '_') rest)
            up = map toUpperAscii w
        in (if up == "LANGUAGE" then words (map (\c -> if c == ',' then ' ' else c) inside)
            else if "OPTIONS" `isPrefixOf` up then [ drop 2 x | x <- words inside, "-X" `isPrefixOf` x ]
            else []) ++ go after
    step es n
      | Just e <- ext n = case e of
          LangExt.TemplateHaskell -> toggle es LangExt.TemplateHaskellQuotes
          _ -> EnumSet.insert e es
      | Just n' <- stripNo n, Just e <- ext n' = EnumSet.delete e es
      | otherwise = es
    stripNo n = if "No" `isPrefixOf` n then Just (drop 2 n) else Nothing
    ext n = M.lookup n extTable

extTable :: M.Map String LangExt.Extension
extTable = M.fromList [ (flagSpecName f, flagSpecFlag f) | f <- xFlags ]

toUpperAscii :: Char -> Char
toUpperAscii c = if c >= 'a' && c <= 'z' then toEnum (fromEnum c - 32) else c

dropTo :: String -> String -> Maybe String
dropTo pat s
  | pat `isPrefixOf` s = Just (drop (length pat) s)
  | otherwise = case s of { [] -> Nothing; (_ : r) -> dropTo pat r }

breakOn :: String -> String -> (String, String)
breakOn pat s
  | pat `isPrefixOf` s = ([], drop (length pat) s)
  | otherwise = case s of
      [] -> ([], [])
      (c : r) -> let (a, b) = breakOn pat r in (c : a, b)

trim :: String -> String
trim = map (\c -> if c == '\t' then ' ' else c) . dropWhile isSpace

-- blank what is not Haskell, keeping every line and column
prepare :: FilePath -> String -> (Bool, String)
prepare p raw = (any fst ls, unlines (map snd ls))
  where
    src | ".lhs" `isSuffixOf` p || ".ly" `isSuffixOf` p = unlit False (lines raw)
        | ".script" `isSuffixOf` p = map ghci (lines raw)
        | otherwise = lines raw
    ls = directives False src
    directives _ [] = []
    directives cont (l : r)
      | cont || isDirective l = (True, "") : directives (not (null l) && last' l == '\\') r
      | otherwise = (False, l) : directives False r
    last' = foldl' (\_ c -> c) ' '
    isDirective l = case l of
      ('#' : r) -> case dropWhile isSpace r of
        (c : _) -> isAlpha c || c == '!' || isDigit c
        [] -> True
      _ -> let l' = dropWhile isSpace l
           in any (`isPrefixOf` l') ["#if", "#else", "#elif", "#endif", "#define", "#undef", "#include", "#error"]
    unlit _ [] = []
    unlit inCode (l : r)
      | "\\begin{code}" `isPrefixOf` l = "" : unlit True r
      | "\\end{code}" `isPrefixOf` l = "" : unlit False r
      | inCode = l : unlit True r
      | ('>' : c) <- l = (' ' : c) : unlit False r
      | ('#' : _) <- l = l : unlit False r
      | otherwise = "" : unlit False r
    ghci l = case dropWhile isSpace l of
      (':' : r) -> let (w, rest) = span (not . isSpace) r
                       n = length l - length rest
                   in if w `elem` ["t", "type", "print", "force", "sprint", "k", "kind", "def", "steplocal", "step", "trace"]
                        then replicate n ' ' ++ rest else ""
      _ -> l

mkOpts :: Exts -> ParserOpts
mkOpts es = mkParserOpts es emptyDiagOpts False False False True

lexAll :: Exts -> StringBuffer -> Either (Int, [Tok]) [Tok]
lexAll es buf = go (initParserState (mkOpts es) buf (mkRealSrcLoc (fsLit "f") 1 1)) []
  where
    go st acc = case unP (lexer False pure) st of
      PFailed st' -> Left (srcLocLine (psRealLoc (loc st')), reverse acc)
      POk st' (L sp t) -> case (t, sp) of
        (ITeof, _) -> Right (reverse acc)
        (_, RealSrcSpan s _) ->
          go st' (Tok (srcSpanStartLine s) (srcSpanStartCol s) (srcSpanEndLine s) (srcSpanEndCol s) t : acc)
        _ -> go st' acc

isPrefixTok :: Token -> Bool
isPrefixTok t = case t of
  ITprefixminus -> True
  ITinteger il -> il_neg il
  ITrational fl -> fl_neg fl
  _ -> False

virtual :: Token -> Bool
virtual t = case t of { ITvccurly -> True; _ -> False }

-- can this token end an operand?
endsOperand :: Token -> Bool
endsOperand t = case t of
  ITcparen -> True
  ITcbrack -> True
  ITccurly -> True
  ITcubxparen -> True
  ITcloseQuote _ -> True
  ITcloseTExpQuote -> True
  _ -> startsAtom t && not (opens t)

opens :: Token -> Bool
opens t = case t of
  IToparen -> True
  ITobrack -> True
  IToubxparen -> True
  ITopenExpQuote _ _ -> True
  ITopenPatQuote -> True
  ITopenDecQuote -> True
  ITopenTypQuote -> True
  ITopenTExpQuote _ -> True
  ITsimpleQuote -> True
  ITtyQuote -> True
  ITdollar -> True
  ITdollardollar -> True
  _ -> False

startsAtom :: Token -> Bool
startsAtom t = case t of
  _ | opens t -> True
  ITvarid _ -> True
  ITconid _ -> True
  ITqvarid _ -> True
  ITqconid _ -> True
  ITlabelvarid {} -> True
  ITunderscore -> True
  ITchar _ _ -> True
  ITstring {} -> True
  ITinteger _ -> True
  ITrational _ -> True
  ITprimchar _ _ -> True
  ITprimstring _ _ -> True
  ITprimint _ _ -> True
  ITprimword _ _ -> True
  ITprimint8 _ _ -> True
  ITprimint16 _ _ -> True
  ITprimint32 _ _ -> True
  ITprimint64 _ _ -> True
  ITprimword8 _ _ -> True
  ITprimword16 _ _ -> True
  ITprimword32 _ _ -> True
  ITprimword64 _ _ -> True
  ITprimfloat _ -> True
  ITprimdouble _ -> True
  ITquasiQuote _ -> True
  ITqQuasiQuote _ -> True
  -- special identifiers
  ITas -> True
  IThiding -> True
  ITqualified -> True
  ITexport -> True
  ITlabel -> True
  ITdynamic -> True
  ITsafe -> True
  ITinterruptible -> True
  ITunsafe -> True
  ITstdcallconv -> True
  ITccallconv -> True
  ITcapiconv -> True
  ITprimcallconv -> True
  ITjavascriptcallconv -> True
  ITfamily -> True
  ITrole -> True
  ITgroup -> True
  ITby -> True
  ITusing -> True
  ITstock -> True
  ITanyclass -> True
  ITvia -> True
  ITunit -> True
  ITsignature -> True
  ITdependency -> True
  ITrequires -> True
  _ -> False

-- block arguments and visible type applications after a function
startsArg :: Token -> Bool
startsArg t = startsAtom t || case t of
  ITtypeApp -> True
  ITlam -> True
  ITlcase -> True
  ITdo {} -> True
  ITcase -> True
  ITif -> True
  ITlet -> True
  _ -> False

classify :: M.Map (Int, Int) () -> [Tok] -> [(Int, Int, String, String)]
classify prefixAt = go []
  where
    go _ [] = []
    go before (t : rest)
      | ITminus <- tTok t, not (inParens before rest) = site before t rest ++ go (t : before) rest
      | otherwise = go (t : before) rest
    -- `(-)`, the operator itself
    inParens before rest = case (before, rest) of
      (b : _, r : _) | IToparen <- tTok b, ITcparen <- tTok r -> True
      _ -> False
    site before t rest =
      let prefix = M.member (tLine t, tCol t) prefixAt
          prev = find (not . virtual . tTok) before
          binary = maybe False (endsOperand . tTok) prev
          nextLit = case rest of
            (r : _) | ITinteger _ <- tTok r -> True
                    | ITrational _ <- tTok r -> True
            _ -> False
          mk c d = [(tLine t, tCol t, c, d)]
          nm = maybe "" (tokName . tTok) prev
          kind = if nextLit then "literal " else "expression "
      in case (binary, prefix) of
           (True, False) -> []
           (True, True) -> mk "arg" (kind ++ nm)
           (False, False)
             | Just IToparen <- tTok <$> prev -> mk "section" kind
             | otherwise -> mk "loose" kind
           (False, True) -> case operandEnd rest of
             Just (n : _)
               | startsArg (tTok n), not (virtual (tTok n)) -> mk "app" (kind ++ tokName (tTok n))
             Just (n : v : _)
               | ITbackquote <- tTok n -> mk "op" (tokName (tTok v))
             Just (n : _)
               | Just o <- opName (tTok n) -> mk "op" o
             _ -> mk (if nextLit then "neglit" else "neg") ""

opName :: Token -> Maybe String
opName t = case t of
  ITvarsym f -> Just (unpackFS f)
  ITconsym f -> Just (unpackFS f)
  ITqvarsym (_, f) -> Just (unpackFS f)
  ITqconsym (_, f) -> Just (unpackFS f)
  ITdot -> Just "."
  ITbang -> Just "!"
  ITtilde -> Just "~"
  ITpercent -> Just "%"
  ITcolon -> Just ":"
  _ -> Nothing

tokName :: Token -> String
tokName t = case t of
  ITvarid f -> unpackFS f
  ITconid f -> unpackFS f
  ITqvarid (m, f) -> unpackFS m ++ "." ++ unpackFS f
  ITqconid (m, f) -> unpackFS m ++ "." ++ unpackFS f
  ITinteger il -> show (il_value il)
  _ -> fromMaybe (takeWhile (not . isSpace) (show t)) (opName t)

-- the tokens after the atomic operand at the head of the list
operandEnd :: [Tok] -> Maybe [Tok]
operandEnd ts = case ts of
  [] -> Nothing
  (t : r)
    | ITminus <- tTok t -> operandEnd r
    | tTok t `isAny` [ITsimpleQuote, ITtyQuote, ITdollar, ITdollardollar] -> operandEnd r
    | opens (tTok t) -> Just (postfix (closeGroup (1 :: Int) r))
    | startsAtom (tTok t) -> Just (postfix r)
    | otherwise -> Nothing
  where
    isAny t cs = any (sameCon t) cs
    sameCon a b = takeWhile (/= ' ') (show a) == takeWhile (/= ' ') (show b)

closeGroup :: Int -> [Tok] -> [Tok]
closeGroup 0 ts = ts
closeGroup _ [] = []
closeGroup n (t : r)
  | tTok t `simple` False = closeGroup (n + 1) r
  | tTok t `simple` True = closeGroup (n - 1) r
  | otherwise = closeGroup n r
  where
    simple k closing = case k of
      IToparen -> not closing
      ITobrack -> not closing
      IToubxparen -> not closing
      ITocurly -> not closing
      ITopenExpQuote _ _ -> not closing
      ITopenPatQuote -> not closing
      ITopenDecQuote -> not closing
      ITopenTypQuote -> not closing
      ITopenTExpQuote _ -> not closing
      ITcparen -> closing
      ITcbrack -> closing
      ITcubxparen -> closing
      ITccurly -> closing
      ITcloseQuote _ -> closing
      ITcloseTExpQuote -> closing
      _ -> False

-- record dots, record braces
postfix :: [Tok] -> [Tok]
postfix ts = case ts of
  (t : r) | ITocurly <- tTok t -> postfix (closeGroup 1 r)
          | ITproj False <- tTok t -> postfix (drop 1 r)
  _ -> ts

check :: Bool -> Exts -> StringBuffer -> String
check True _ _ = "skip-cpp"
check False es buf = case (parse es, parse (EnumSet.insert LangExt.LexicalNegation es)) of
    (Nothing, _) -> "skip-parse"
    (Just _, Nothing) -> "parsefail"
    (Just a, Just b) | dump a == dump b -> "same"
                     | otherwise -> "astdiff"
  where
    parse e = case unP parseModuleNoHaddock (initParserState (mkOpts e) buf (mkRealSrcLoc (fsLit "f") 1 1)) of
      POk _ m -> Just (unLoc m)
      PFailed _ -> Nothing
    dump m = renderWithContext defaultSDocContext (showAstData BlankSrcSpan BlankEpAnnotations (norm m))

-- one form for a negated literal, whichever way it was lexed
norm :: forall a. Data a => a -> a
norm = onType pat . onType expr . gmapT norm
  where
    onType :: forall x y. (Typeable x, Typeable y) => (y -> y) -> x -> x
    onType g x = fromMaybe x (cast g >>= \g' -> Just (g' x))
    expr :: HsExpr GhcPs -> HsExpr GhcPs
    expr e = case e of
      NegApp _ (L _ (HsOverLit x l)) _ | Just l' <- negLit l -> HsOverLit x l'
      HsOverLit x l -> HsOverLit x (plain l)
      _ -> e
    pat :: Pat GhcPs -> Pat GhcPs
    pat p = case p of
      NPat x (L a l) (Just _) q | Just l' <- negLit l -> NPat x (L a l') Nothing q
      NPat x (L a l) n q -> NPat x (L a (plain l)) n q
      _ -> p

negLit :: HsOverLit GhcPs -> Maybe (HsOverLit GhcPs)
negLit l = case ol_val l of
  HsIntegral i | not (il_neg i) -> Just l { ol_val = HsIntegral (blankI (negateIntegralLit i)) }
  HsFractional r | not (fl_neg r) -> Just l { ol_val = HsFractional (blankF (negateFractionalLit r)) }
  _ -> Nothing

plain :: HsOverLit GhcPs -> HsOverLit GhcPs
plain l = case ol_val l of
  HsIntegral i -> l { ol_val = HsIntegral (blankI i) }
  HsFractional r -> l { ol_val = HsFractional (blankF r) }
  _ -> l

-- no signatures: the bootstrap compiler's literals take no pass argument
blankI i = i { il_text = NoSourceText }

blankF r = r { fl_text = NoSourceText }

putEdit :: FilePath -> Edit -> IO ()
putEdit p e = putStrLn $ intercalate "\t" $ case e of
  Ins l c x -> ["EDIT", p, show l, show c, "ins", x]
  Del l c n -> ["EDIT", p, show l, show c, "del", show n]
  Hand l c w -> ["HAND", p, show l, show c, w]

data Edit = Ins !Int !Int String | Del !Int !Int !Int | Hand !Int !Int String

editsOf :: M.Map (Int, Int) () -> [Tok] -> [Edit]
editsOf prefixAt toks = concat
  [ edit t rest | (before, t, rest) <- zippers [] toks, ITminus <- [tTok t]
                , not (opInParens before rest), not (fixityDecl before) ]
  where
    zippers _ [] = []
    zippers b (t : r) = (b, t, r) : zippers (t : b) r
    opInParens b r = case (b, r) of
      (x : _, y : _) | IToparen <- tTok x, ITcparen <- tTok y -> True
      _ -> False
    fixityDecl b = case dropWhile (\x -> sepInFixity (tTok x)) b of
      (x : _) | ITinfixl <- tTok x -> True
              | ITinfixr <- tTok x -> True
              | ITinfix <- tTok x -> True
      _ -> False
    sepInFixity k = case k of { ITinteger _ -> True; ITcomma -> True; ITvarsym _ -> True; _ -> False }
    edit t rest = case rest of
      [] -> []
      (o : _)
        | binaryAt t -> [ Ins (tELine t) (tECol t) " " | isPrefix t ]
        | otherwise -> unary t o rest
    isPrefix t = M.member (tLine t, tCol t) prefixAt
    binaries = M.fromList
      [ ((tLine t, tCol t), ()) | (b, t, _) <- zippers [] toks, ITminus <- [tTok t]
      , Just x <- [find (not . virtual . tTok) b], endsOperand (tTok x) ]
    binaryAt t = M.member (tLine t, tCol t) binaries
    unary t o rest
      | tLine o /= tLine t = [Hand (tLine t) (tCol t) "operand on another line"]
      | otherwise = case application rest of
          Nothing -> [ Hand (tLine t) (tCol t) "operand is a block" | not (isPrefix t) || blockAfter rest ]
          Just (atomic, lastTok, after) ->
            let close = [ Del (tELine t) (tECol t) (tCol o - tECol t) | tCol o > tECol t ]
                wrap end = close ++ [Ins (tLine o) (tCol o) "(", Ins (tELine end) (tECol end) ")"]
            in case nextOp after of
                 Just _ | not (all (`elem` harmless) (termOps after)) ->
                   maybe [Hand (tLine t) (tCol t) "term holds a block"] wrap (term lastTok after)
                 _ | atomic -> close
                   | otherwise -> wrap lastTok
    blockAfter rest = case operandEnd rest of
      Just (n : _) -> startsArg (tTok n)
      _ -> False

-- the operator at the head of the tokens, and what follows it
nextOp :: [Tok] -> Maybe (String, [Tok])
nextOp ts = case ts of
  (a : _) | tCol a == 1 -> Nothing  -- see application
  (a : v : b : r) | ITbackquote <- tTok a, ITbackquote <- tTok b -> Just (tokName (tTok v), r)
  (a : r) | Just o <- opName (tTok a) -> Just (o, r)
  _ -> Nothing

-- a function application at the head of the tokens: is it one atom, its last
-- token, and the tokens after it. A token in the first column starts a new
-- declaration: a module without a header has no layout tokens at its top level
application :: [Tok] -> Maybe (Bool, Tok, [Tok])
application ts = do
  rest <- operandEnd ts
  go True (lastBefore ts rest) rest
  where
    go atomic l rest = case rest of
      (n : _) | tCol n == 1 -> Just (atomic, l, rest)
      (n : r) | ITtypeApp <- tTok n -> operandEnd r >>= \r' -> go False (lastBefore r r') r'
              | startsAtom (tTok n) -> operandEnd rest >>= \r' -> go False (lastBefore rest r') r'
              | startsArg (tTok n) -> Nothing
      _ -> Just (atomic, l, rest)

-- the last token before a suffix of the list
lastBefore :: [Tok] -> [Tok] -> Tok
lastBefore ts rest = case drop (length ts - length rest - 1) ts of
  (t : _) -> t
  [] -> error "lastBefore: empty"

-- the end of the multiplicative term whose first application ends at the token
term :: Tok -> [Tok] -> Maybe Tok
term l after = case nextOp after of
  Just (nm, r) | nm `notElem` lowOps -> do
    (_, l', after') <- application r
    term l' after'
  _ -> Just l

-- the operators of the rest of a multiplicative term
termOps :: [Tok] -> [String]
termOps after = case nextOp after of
  Just (nm, r) | nm `notElem` lowOps -> nm : maybe ["a block"] (\(_, _, r') -> termOps r') (application r)
  _ -> []

-- operators under which the two readings have the same value: `*` and `/`
-- anywhere in the term, and one that binds tighter than they do after them
harmless :: [String]
harmless = ["*", "/"]

-- operators that bind no tighter than the minus, those met in the sources
lowOps :: [String]
lowOps = [ "+", "-", "&&", "||", "==", "/=", "<", ">", "<=", ">=", ":", "++", "$", "$!", "<$>", "<$", "$>"
         , "<*>", "*>", "<*", ">>=", ">>", "=<<", ".|.", "xor", "<>", "<|>", "&", "seq", ":+", ":+:", "?", "@?=", "===", "~=" ]
