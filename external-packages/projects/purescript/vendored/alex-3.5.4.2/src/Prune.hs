-- -----------------------------------------------------------------------------
--
-- Prune.hs, part of Alex
--
-- The templates define every function a lexer of a given wrapper may need,
-- and a lexer uses only some of them. An unused top-level binding and an
-- unused import are errors in this compiler, with no flag to switch them
-- off, so the generated module keeps only what it uses: 'render' resolves
-- the templates' conditionals on Alex's own ALEX_ macros, keeps the
-- template declarations the lexer's code reaches (all of them when the
-- module exports everything), and the imports the kept code and the
-- lexer's code use.
--
-- ----------------------------------------------------------------------------}

module Prune (Piece(..), render, exportsAll) where

import Prelude

import Data.Char (isAlpha, isAlphaNum, isDigit, isSpace, isUpper)
import Data.List (isPrefixOf)
import Data.Set (Set)
import qualified Data.Set as Set

-- | A part of the generated module, in output order.
data Piece
  = Code String              -- ^ the lexer's code or generated tables, verbatim
  | Template [String] String -- ^ template text and the ALEX_ macros it sees
  | Imports [String]         -- ^ import lines, each kept when used

-- -----------------------------------------------------------------------------
-- Rendering

-- | Render the pieces. With 'True', a template declaration the lexer's
-- code does not reach is left out; with 'False' (a module that exports
-- everything) every declaration stays. Imports are pruned either way.
render :: Bool -> [Piece] -> String
render pruneDecls pieces = concatMap emit resolved
  where
    -- every declaration gets a number of its own, across the templates
    resolved = number 0 (map resolve pieces)
    resolve (Code c) = RCode c
    resolve (Imports ls) = RImports ls
    resolve (Template defs txt) = RUnits (units (cpp (Set.fromList defs) (lines txt)))
    number :: Int -> [Resolved] -> [Resolved]
    number _ [] = []
    number n (RUnits us : rest) =
      RUnits (zipWith (\i u -> u { unitId = i }) [n ..] us) : number (n + length us) rest
    number n (r : rest) = r : number n rest

    allUnits = concat [ us | RUnits us <- resolved ]
    macros = [ (n, unitTokens u) | u <- allUnits, Macro n <- [unitKind u] ]
    expand = expandMacros macros

    roots = Set.unions [ expand (codeTokens c) | RCode c <- resolved ]
    live
      | pruneDecls = closure expand roots allUnits
      | otherwise = Set.unions (roots : map (Set.fromList . unitNames) allUnits)
    kept = filter (keepUnit live) allUnits
    keptIds = map unitId kept
    -- a macro's body counts where the macro is used, not where it is defined
    used = Set.unions (roots : [ expand (unitTokens u) | u <- kept, counts u ])
    counts u = case unitKind u of
      Import -> False
      Macro _ -> False
      _ -> True
    importLines = [ l | RImports ls <- resolved, l <- ls ]
                  ++ [ l | u <- kept, isImport u, l <- unitBody u ]
    -- the lexer's own imports: a name one of them provides needs no
    -- template import, which GHC would then report as redundant
    userImports = [ imp | RCode c <- resolved, l <- importDecls c, Just imp <- [parseImport l] ]
    imports = pruneImports userImports used importLines

    emit (RCode c) = c
    emit (RImports ls) = concatMap (\l -> maybe "" (++ "\n") (lookup l imports)) ls
    emit (RUnits us) = concatMap emitUnit us
    emitUnit u
      | unitId u `notElem` keptIds = ""
      | isImport u = concatMap (\l -> maybe "" (++ "\n") (lookup l imports)) (unitBody u)
      | otherwise = unlines (unitLines u)

data Resolved = RCode String | RImports [String] | RUnits [Unit]

-- -----------------------------------------------------------------------------
-- Conditionals

-- | Resolve the conditionals whose macros are all ALEX_ ones, given the
-- defined set; any other conditional (WORDS_BIGENDIAN) stays as it is.
cpp :: Set String -> [String] -> [String]
cpp defs = walk []
  where
    -- a frame: Nothing for a conditional left in place, or Just (taken,
    -- active) for a resolved one
    walk :: [(Bool, Maybe (Bool, Bool))] -> [String] -> [String]
    walk _ [] = []
    walk stack (l : rest) = case directive l of
      Just (d, arg)
        | d `elem` ["if", "ifdef", "ifndef"] -> case condition d arg of
            Just v -> walk ((on, Just (v, on && v)) : stack) rest
            Nothing -> keep ((on, Nothing) : stack)
        | d == "elif", ((p, Just (taken, _)) : st) <- stack, Just v <- condition "if" arg
          -> walk ((p, Just (taken || v, p && not taken && v)) : st) rest
        | d == "else", ((p, Just (taken, _)) : st) <- stack
          -> walk ((p, Just (True, p && not taken)) : st) rest
        | d == "endif", ((_, Just _) : st) <- stack -> walk st rest
        | d == "endif", (_ : st) <- stack -> keep st
      _ -> keep stack
      where
        on = case stack of
          (_, Just (_, active)) : _ -> active
          (p, Nothing) : _ -> p
          [] -> True
        keep st = if on then l : walk st rest else walk st rest

    condition :: String -> String -> Maybe Bool
    condition "ifdef" arg = alexMacro (strip arg) >>= Just . (`Set.member` defs)
    condition "ifndef" arg = alexMacro (strip arg) >>= Just . not . (`Set.member` defs)
    condition _ arg = case parseOr (cppTokens arg) of
      Just (v, []) -> v
      _ -> Nothing

    alexMacro m | "ALEX_" `isPrefixOf` m = Just m
                | otherwise = Nothing

    -- || over && over ! over defined(X) and parentheses; Nothing inside the
    -- result when a macro is not an ALEX_ one
    parseOr ts = do
      (a, ts1) <- parseAnd ts
      orRest a ts1
    orRest a ("||" : ts) = do
      (b, ts1) <- parseAnd ts
      orRest ((||) <$> a <*> b) ts1
    orRest a ts = Just (a, ts)
    parseAnd ts = do
      (a, ts1) <- parseNot ts
      andRest a ts1
    andRest a ("&&" : ts) = do
      (b, ts1) <- parseNot ts
      andRest ((&&) <$> a <*> b) ts1
    andRest a ts = Just (a, ts)
    parseNot ("!" : ts) = do
      (a, ts1) <- parseNot ts
      Just (not <$> a, ts1)
    parseNot ("defined" : "(" : m : ")" : ts) = Just (alexMacro m >>= Just . (`Set.member` defs), ts)
    parseNot ("defined" : m : ts) = Just (alexMacro m >>= Just . (`Set.member` defs), ts)
    parseNot ("(" : ts) = do
      (a, ts1) <- parseOr ts
      case ts1 of
        ")" : ts2 -> Just (a, ts2)
        _ -> Nothing
    parseNot _ = Nothing

directive :: String -> Maybe (String, String)
directive ('#' : l) =
  let (d, arg) = span isAlpha (dropWhile isSpace l)
  in if null d then Nothing else Just (d, dropComment arg)
directive _ = Nothing

-- the /* */ or // comment after a directive
dropComment :: String -> String
dropComment s = case s of
  [] -> []
  '/' : '*' : _ -> []
  '/' : '/' : _ -> []
  c : cs -> c : dropComment cs

cppTokens :: String -> [String]
cppTokens s = case s of
  [] -> []
  c : cs
    | isSpace c -> cppTokens cs
    | c `elem` "()!" -> [c] : cppTokens cs
    | c == '|', '|' : cs' <- cs -> "||" : cppTokens cs'
    | c == '&', '&' : cs' <- cs -> "&&" : cppTokens cs'
    | isAlphaNum c || c == '_' ->
        let (w, rest) = span (\x -> isAlphaNum x || x == '_') s in w : cppTokens rest
    | otherwise -> [c] : cppTokens cs

strip :: String -> String
strip = reverse . dropWhile isSpace . reverse . dropWhile isSpace

-- -----------------------------------------------------------------------------
-- Declarations

data Kind
  = Value                -- ^ a binding, its signature or a pragma for it
  | TypeDecl             -- ^ data, newtype or type
  | Instance [String]    -- ^ an instance, with the types of its head
  | Macro String         -- ^ a #define, always kept
  | Import               -- ^ an import declaration
  | Verbatim             -- ^ anything else, always kept

data Unit = Unit
  { unitId    :: Int
  , unitKind  :: Kind
  , unitNames :: [String]  -- ^ the names it defines
  , unitLines :: [String]  -- ^ its text, with the comments that belong to it
  , unitBody  :: [String]  -- ^ its text alone
  }

isImport :: Unit -> Bool
isImport u = case unitKind u of
  Import -> True
  _ -> False

unitTokens :: Unit -> Set String
unitTokens u = codeTokens (unlines (unitBody u))

-- | Split resolved template lines into declarations. A declaration starts
-- at a line in column 0 that is not a comment, a blank or a conditional;
-- indented lines, blanks inside it and conditionals continue it. A comment
-- right after a declaration's line belongs to it; one after a blank line
-- belongs to the next declaration, as do the blanks before it.
units :: [String] -> [Unit]
units = go [] Nothing
  where
    -- pending: lines waiting for the next declaration; cur: the open one,
    -- with its leading lines, its body and its trailing blanks
    go :: [String] -> Maybe ([String], [String], [String]) -> [String] -> [Unit]
    go pending cur [] = close cur ++ [ mk Verbatim [] pending [] | not (null pending) ]
    go pending cur (l : rest) = case cur of
      Just (lead, body, blanks)
        | all isSpace l -> go pending (Just (lead, body, blanks ++ [l])) rest
        | isComment l, null blanks -> go pending (Just (lead, body ++ [l], [])) rest
        | isComment l -> close (Just (lead, body, [])) ++ go (blanks ++ [l]) Nothing rest
        | isContinuation l -> go pending (Just (lead, body ++ blanks ++ [l], [])) rest
        | otherwise -> close (Just (lead, body, [])) ++ go [] (Just (blanks, [l], [])) rest
      Nothing
        | all isSpace l || isComment l -> go (pending ++ [l]) Nothing rest
        | otherwise -> go [] (Just (pending, [l], [])) rest

    close Nothing = []
    close (Just (lead, body, blanks)) = [ classify lead body blanks ]

    isComment l = "--" `isPrefixOf` l
    isContinuation l = case l of
      c : _ | isSpace c -> True
      '#' : _ -> maybe True (\(d, _) -> d /= "define") (directive l)
      _ -> False

    classify lead body trailing = case body of
      [] -> mk Verbatim [] lead trailing
      first : _
        | Just ("define", arg) <- directive first ->
            let n = takeWhile (\c -> isAlphaNum c || c == '_') (dropWhile isSpace arg)
            in mk (Macro n) [] lead body `withTrailing` trailing
        | '#' : _ <- first -> mk Verbatim [] lead body `withTrailing` trailing
        | "import " `isPrefixOf` first -> mk Import [] lead body `withTrailing` trailing
        | any (`isPrefixOf` first) ["data ", "newtype "] ->
            mk TypeDecl (dataNames ts) lead body `withTrailing` trailing
        | "type " `isPrefixOf` first -> mk TypeDecl (take 1 (filter isConid (drop 1 ts))) lead body `withTrailing` trailing
        | "instance " `isPrefixOf` first ->
            mk (Instance (drop 1 (filter isConid (takeWhile (/= "where") (drop 1 ts))))) [] lead body `withTrailing` trailing
        | otherwise -> mk Value (valueName ts) lead body `withTrailing` trailing
        where ts = structTokens (unlines body)

    mk kind names lead body = Unit { unitId = 0, unitKind = kind, unitNames = names
                                   , unitLines = lead ++ body, unitBody = body }
    withTrailing u trailing = u { unitLines = unitLines u ++ trailing }

-- the name a value declaration defines: a pragma's, an infix definition's
-- (x `f` y), or the first word's
valueName :: [String] -> [String]
valueName ts = case ts of
  "{-#" : _ : n : _ -> [n]
  "(" : rest | (_ : "`" : n : "`" : _) <- rest -> [n]
  n : _ | isVarid n -> [n]
  _ -> []

-- the type, its constructors and its fields
dataNames :: [String] -> [String]
dataNames ts = case filter isConid (take 2 ts) of
  ty : _ -> ty : constrs (drop 1 (dropWhile (/= "=") ts))
  [] -> []
  where
    constrs xs = case dropWhile (`elem` ["!", "{-#", "UNPACK", "#-}"]) xs of
      c : rest | isConid c -> c : fields 0 rest
      _ -> []
    fields :: Int -> [String] -> [String]
    fields _ [] = []
    fields depth (x : rest)
      | x == "deriving" && depth == 0 = []
      | x == "|" && depth == 0 = constrs rest
      | x `elem` ["{", "("] = fields (depth + 1) rest
      | x `elem` ["}", ")"] = fields (depth - 1) rest
      | depth == 1, isVarid x, ("::" : _) <- rest = x : fields depth rest
      | depth == 1, isVarid x, ("," : _) <- rest = x : fields depth rest
      | otherwise = fields depth rest

isConid, isVarid :: String -> Bool
isConid n = case n of
  c : _ -> isUpper c
  [] -> False
isVarid n = case n of
  c : _ -> (isAlpha c && not (isUpper c)) || c == '_'
  [] -> False

keepUnit :: Set String -> Unit -> Bool
keepUnit live u = case unitKind u of
  Value -> null (unitNames u) || any (`Set.member` live) (unitNames u)
  TypeDecl -> null (unitNames u) || any (`Set.member` live) (unitNames u)
  Instance tys -> any (`Set.member` live) tys
  Macro _ -> True
  Import -> True
  Verbatim -> True

-- | The names reachable from the roots through the declarations.
closure :: (Set String -> Set String) -> Set String -> [Unit] -> Set String
closure expand roots us = loop roots (filter reachable us)
  where
    reachable u = case unitKind u of
      Value -> True
      TypeDecl -> True
      Instance _ -> True
      _ -> False
    loop live pending =
      let (now, later) = partitionBy (keepUnit live) pending
      in if null now then live
         else loop (Set.unions (live : map (expand . unitTokens) now)) later
    partitionBy p xs = (filter p xs, filter (not . p) xs)

-- | Add, for every macro named, the tokens of its body, transitively.
expandMacros :: [(String, Set String)] -> Set String -> Set String
expandMacros macros = grow Set.empty
  where
    grow seen ts =
      let new = [ b | (n, b) <- macros, n `Set.member` ts, not (n `Set.member` seen) ]
          seen' = Set.union seen (Set.fromList [ n | (n, _) <- macros, n `Set.member` ts ])
      in if null new then ts else grow seen' (Set.unions (ts : new))

-- -----------------------------------------------------------------------------
-- Imports

-- | For each import line, the line to write, if it is kept: an item list
-- keeps the items used, a qualified import is kept when its qualifier is
-- used with a name it provides.
pruneImports :: [ImportDecl] -> Set String -> [String] -> [(String, String)]
pruneImports userImps used ls = [ (l, l') | l <- ls, Just l' <- [decide l] ]
  where
    decide l
      | '#' : _ <- l = Just l
      | otherwise = case parseImport l of
          Nothing -> Just l
          Just imp
            | impHiding imp || not (impHasList imp) ->
                if not (impQualified imp) || l `elem` assigned then Just l else Nothing
            | impQualified imp ->
                if any (\i -> any (\n -> (impAlias imp ++ "." ++ n) `Set.member` used && not (covered True imp n))
                               (itemNames i)) (impItems imp)
                  then Just l else Nothing
            | otherwise ->
                let items = filter (itemUsed imp) (impItems imp)
                in if null items then Nothing
                   else Just (impHead imp ++ " (" ++ commaSep (map itemText items) ++ ")")

    itemUsed imp i = any (\n -> n `Set.member` used && not (covered False imp n)) (itemNames i)
                     || (impAlias imp /= impModule imp && ("Q:" ++ impAlias imp) `Set.member` used)

    -- whether one of the lexer's own imports of the same module provides
    -- the name, qualified with the same alias or unqualified
    covered qualified imp n = any (\u -> impModule u == impModule imp && provides u n
                                        && (if qualified then impAlias u == impAlias imp
                                            else not (impQualified u))) userImps
    provides u n
      | not (impHasList u) = True
      | impHiding u = n `notElem` concatMap itemNames (impItems u)
      | otherwise = n `elem` concatMap itemNames (impItems u)

    -- the qualified imports without an item list, grouped by alias: each
    -- name used with the alias goes to the import that provides it
    open = [ (l, imp) | l <- ls, Just imp <- [parseImport l], impQualified imp
                      , impHiding imp || not (impHasList imp) ]
    assigned = [ l | (l, imp) <- open
                   , any (\n -> provider (impAlias imp) n == Just l) (qualifiedNames (impAlias imp)) ]
    qualifiedNames q = [ drop (length q + 1) t | t <- Set.toList used, (q ++ ".") `isPrefixOf` t
                                               , not ("Q:" `isPrefixOf` t) ]
    provider q n =
      let group = [ (l, imp) | (l, imp) <- open, impAlias imp == q ]
          listed = [ l | l <- ls, Just imp <- [parseImport l], impQualified imp, impAlias imp == q
                       , not (impHiding imp), impHasList imp, n `elem` concatMap itemNames (impItems imp) ]
          special = [ l | (l, imp) <- group, claims (impModule imp) n ]
          general = [ l | (l, imp) <- group, not (claimsAny (impModule imp)) ]
      in case listed ++ special ++ general of
           p : _ | Just imp <- parseImport p, covered True imp n -> Nothing
                 | otherwise -> Just p
           [] -> Nothing

    -- the modules a shared alias draws particular names from
    claims m n
      | "Internal" `isSuffixOf'` m = n `elem` ["w2c", "c2w"]
      | "Unsafe" `isSuffixOf'` m = "unsafe" `isPrefixOf` n
      | otherwise = False
    claimsAny m = "Internal" `isSuffixOf'` m || "Unsafe" `isSuffixOf'` m
    isSuffixOf' s m = reverse s `isPrefixOf` reverse m

    commaSep = foldr1' (\a b -> a ++ "," ++ b)
    foldr1' f xs = case xs of
      [] -> ""
      [x] -> x
      x : rest -> f x (foldr1' f rest)

data ImportDecl = ImportDecl
  { impQualified :: Bool
  , impModule    :: String
  , impAlias     :: String
  , impHiding    :: Bool
  , impHasList   :: Bool
  , impItems     :: [Item]
  , impHead      :: String  -- ^ the line up to its item list
  }

data Item = Item { itemText :: String, itemNames :: [String] }

parseImport :: String -> Maybe ImportDecl
parseImport l = case words before of
  "import" : rest ->
    let qual = "qualified" `elem` rest
        ws = filter (/= "qualified") rest
    in case ws of
         m : more ->
           let alias = case dropWhile (/= "as") more of
                 _ : a : _ -> a
                 _ -> m
               hiding = "hiding" `elem` more
           in Just ImportDecl { impQualified = qual, impModule = m, impAlias = alias
                          , impHiding = hiding, impHasList = not (null list)
                          , impItems = items, impHead = strip before }
         [] -> Nothing
  _ -> Nothing
  where
    (before, list) = break (== '(') l
    items = map item (splitTop (inner list))
    inner s = case s of
      '(' : xs -> take (length xs - length (takeWhile (/= ')') (reverse xs)) - 1) xs
      _ -> ""
    item t =
      let t' = strip t
          (n, sub) = break (== '(') t'
          subs = filter (/= "..") (map strip (splitTop (inner sub)))
      in Item { itemText = t'
              , itemNames = if take 1 t' == "(" then [strip (filter (`notElem` "()") t')]
                            else if null sub then [strip n]
                            else if null subs then [strip n] else subs }

-- split at the commas outside parentheses
splitTop :: String -> [String]
splitTop = go (0 :: Int) ""
  where
    go _ acc [] = [ reverse acc | not (all isSpace acc) ]
    go d acc (c : cs)
      | c == ',' && d == 0 = reverse acc : go d "" cs
      | c == '(' = go (d + 1) (c : acc) cs
      | c == ')' = go (d - 1) (c : acc) cs
      | otherwise = go d (c : acc) cs

-- -----------------------------------------------------------------------------
-- Tokens

-- | The import declarations of a piece of code, each on one line.
importDecls :: String -> [String]
importDecls = go . lines
  where
    go ls = case ls of
      [] -> []
      l : rest
        | "import " `isPrefixOf` l ->
            let (more, rest') = span indented rest
            in unwords (l : map strip more) : go rest'
        | otherwise -> go rest
    indented l = case l of
      c : _ -> isSpace c
      [] -> False

-- | The names a piece of code mentions: identifiers (with a MagicHash #),
-- operators, qualified names, and for each qualifier "Q:" and its name.
-- Comments, pragmas, strings and characters are left out, and so are the
-- import declarations, which use nothing.
codeTokens :: String -> Set String
codeTokens = Set.fromList . concatMap expandQ . filter named . tokenize . mask . unlines
           . filter (not . isImportLine) . importFree . lines
  where
    named t = case t of
      c : _ -> isAlpha c || c == '_' || isSymbol c
      [] -> False
    expandQ t = case qualifier t of
      Just q -> [t, "Q:" ++ q]
      Nothing -> [t]
    isImportLine l = "import " `isPrefixOf` l
    -- an import's continuation lines are indented under it
    importFree ls = case ls of
      [] -> []
      l : rest
        | isImportLine l -> l : importFree (dropWhile indented rest)
        | otherwise -> l : importFree rest
    indented l = case l of
      c : _ -> isSpace c
      [] -> False

-- the module part of a qualified name: its constructor segments before
-- the variable, operator or last constructor that ends it
qualifier :: String -> Maybe String
qualifier t = case segments t of
  [] -> Nothing
  q -> Just (joinDots q)
  where
    segments s = case span (\c -> isAlphaNum c || c == '_' || c == '\'' || c == '#') s of
      (m@(c : _), '.' : rest@(r : _))
        | isUpper c -> if isUpper r then m : segments rest else [m]
      _ -> []
    joinDots xs = case xs of
      [] -> ""
      [x] -> x
      x : more -> x ++ "." ++ joinDots more

-- | The structural tokens of a declaration: names, operators and
-- punctuation, comments and strings removed but pragmas kept.
structTokens :: String -> [String]
structTokens = tokenize . maskWith True

isSymbol :: Char -> Bool
isSymbol c = c `elem` "!#$%&*+./<=>?@\\^|-~:"

tokenize :: String -> [String]
tokenize s = case s of
  [] -> []
  '{' : '-' : '#' : rest -> "{-#" : tokenize rest
  '#' : '-' : '}' : rest -> "#-}" : tokenize rest
  c : rest
    | isSpace c -> tokenize rest
    | isUpper c -> let (n, rest') = qualName s in n : tokenize rest'
    | isAlpha c || c == '_' -> let (n, rest') = ident s in n : tokenize rest'
    | isDigit c -> tokenize (dropWhile (\x -> isAlphaNum x || x == '.' || x == '_') rest)
    | isSymbol c -> let (o, rest') = span isSymbol s in o : tokenize rest'
    | otherwise -> [c] : tokenize rest
  where
    ident xs = let (n, rest) = span (\x -> isAlphaNum x || x == '_' || x == '\'') xs
                   (hs, rest') = span (== '#') rest
               in (n ++ hs, rest')
    -- Mod.Sub.name, Mod.Sub.op or a constructor
    qualName xs =
      let (n, rest) = ident xs
      in case rest of
           '.' : c : _
             | isUpper c -> let (n', rest') = qualName (drop 1 rest) in (n ++ "." ++ n', rest')
             | isAlpha c || c == '_' -> let (n', rest') = ident (drop 1 rest) in (n ++ "." ++ n', rest')
             | isSymbol c -> let (o, rest') = span isSymbol (drop 1 rest) in (n ++ "." ++ o, rest')
           _ -> (n, rest)

mask :: String -> String
mask = maskWith False

-- | Blank out comments, strings and character literals (and pragmas,
-- unless asked to keep them), keeping the newlines.
maskWith :: Bool -> String -> String
maskWith keepPragmas = go
  where
    go s = case s of
      [] -> []
      '{' : '-' : '#' : rest | keepPragmas -> '{' : '-' : '#' : go rest
      '{' : '-' : rest -> "  " ++ block (1 :: Int) rest
      '-' : '-' : rest
        | (ds, after) <- span (== '-') rest
        , not (startsSymbol after) -> blankLine (2 + length ds) after
      '"' : rest -> ' ' : str rest
      c : '\'' : rest | isAlphaNum c || c == '_' || c == '\'' -> c : '\'' : go rest
      '\'' : rest -> ' ' : chr rest
      c : rest -> c : go rest
    startsSymbol r = case r of
      c : _ -> isSymbol c && c /= '-'
      [] -> False
    blankLine n rest = let (l, more) = break (== '\n') rest
                       in replicate (n + length l) ' ' ++ go more
    block :: Int -> String -> String
    block _ [] = []
    block d s = case s of
      '-' : '}' : rest -> "  " ++ (if d == 1 then go rest else block (d - 1) rest)
      '{' : '-' : rest -> "  " ++ block (d + 1) rest
      c : rest -> blank c : block d rest
    str s = case s of
      '\\' : c : rest -> blank c : ' ' : str rest
      '"' : rest -> ' ' : go rest
      c : rest -> blank c : str rest
      [] -> []
    -- a character literal, or a lone quote (a promoted constructor)
    chr s = case s of
      '\\' : rest -> let (l, more) = break (== '\'') rest
                     in map blank ('\\' : l) ++ go (drop 1 more)
      c : '\'' : rest -> blank c : ' ' : go rest
      _ -> go s
    blank c = if c == '\n' then '\n' else ' '

-- | Whether a lexer's header code declares a module that exports
-- everything: no export list, or one that names the module itself.
exportsAll :: String -> Bool
exportsAll code = case dropWhile (/= "module") (tokenize (mask code)) of
  "module" : name : rest -> case rest of
    "where" : _ -> True
    "(" : more -> "module" `elem` exportList more && selfExport name (exportList more)
    _ -> False
  _ -> False
  where
    exportList = go (1 :: Int)
      where go _ [] = []
            go d (t : ts)
              | t == "(" = t : go (d + 1) ts
              | t == ")" = if d == 1 then [] else t : go (d - 1) ts
              | otherwise = t : go d ts
    selfExport name ts = case ts of
      "module" : m : rest -> m == name || selfExport name rest
      _ : rest -> selfExport name rest
      [] -> False
