-- Dead-code pass 3 (TODO.md, "Dead code"): dumps what tools/dead/cons.rb
-- needs from the HIE files tools/dead/hie.rb writes, one TSV line per
-- fact, from the source nodes only (a derived instance's code is
-- generated and names no constructor, so the deriving clauses are dumped
-- instead):
--   occ   src mod occ ns L C ctx role top flags key
--   con   src L C type con declL declC
--   deriv src L type class,...     (a deriving clause)
--   sderiv src L name,...          (a standalone deriving declaration)
--   conpat src L C con form arg;arg;... top clause span context flags
--   condecl src span con,...       (a constructor's declaration)
--   fielddecl src span field,...   (a record field's declaration)
--   fieldbind src span field       (a field's binding in a record
--                                    construction, update or pattern)
--   export src module name...         (the module's exports, children too)
-- mod is the Name's module ("" for a local Name), ns is v, d, t or tv,
-- ctx the occurrence's contexts, role whether the nearest annotated node
-- is a pattern, an expression or a type, top the span of the enclosing
-- top-level declaration, flags `patsyn` inside a pattern synonym and
-- `deriv` inside a deriving clause, and key the Name's unique (a local
-- Name is told apart by it). A conpat's form is prefix, infix or
-- record; a positional argument is wild, uvar (an underscored variable),
-- var or other, and a record argument field@L:C=kind (the position of
-- its binding), kind pun or `..` for a wildcard. Built with the compiler that wrote the HIE files:
--   ghc -package ghc -o hie-uses tools/dead/HieUses.hs
module Main (main) where

import Prelude
import Control.Monad (forM_, when)
import qualified Data.Map.Strict as M
import qualified Data.Set as S
import Data.List (intercalate, sortOn)
import Data.Maybe (listToMaybe)
import System.Environment (getArgs)
import GHC.Iface.Ext.Types
import GHC.Iface.Ext.Binary (readHieFile, hie_file_result)
import GHC.Types.Name (Name, nameOccName, nameModule_maybe, nameUnique)
import GHC.Types.Name.Occurrence (occNameString, isDataOcc, isTcOcc, isTvOcc)
import GHC.Types.Name.Cache (newNameCache)
import GHC.Types.Avail (availNames)
import GHC.Unit.Module (moduleNameString, moduleName)
import GHC.Types.SrcLoc (RealSrcSpan, srcSpanStartLine, srcSpanStartCol, srcSpanEndLine, srcSpanEndCol)
import GHC.Data.FastString (unpackFS)

main :: IO ()
main = do
  files <- getArgs
  nc <- newNameCache
  forM_ files $ \f -> do
    r <- readHieFile nc f
    let hf = hie_file_result r
        src = hie_hs_file hf
    putRow ([ "export", src, moduleNameString (moduleName (hie_module hf)) ]
            ++ map qual (concatMap availNames (hie_exports hf)))
    forM_ (M.elems (getAsts (hie_asts hf))) $ \root ->
      -- the root is the module; its children are the top-level declarations
      forM_ (nodeChildren root) $ \top ->
        walk src (spanText (nodeSpan top)) [] Nothing top

-- The state passed down: the annotations and spans of the ancestors,
-- nearest first, and the type a DataDecl declares.
walk :: FilePath -> String -> [(S.Set (String, String), RealSrcSpan)] -> Maybe Name -> HieAST TypeIndex -> IO ()
walk src top ancestors dataTy node = do
  let ni = sourceInfo node
      anns = maybe S.empty (S.map (\a -> (unpackFS (nodeAnnotConstr a), unpackFS (nodeAnnotType a))) . nodeAnnotations) ni
      chain = (anns, nodeSpan node) : ancestors
      idents = maybe [] (\i -> [ (n, identInfo d) | (Right n, d) <- M.toList (nodeIdentifiers i) ]) ni
      s = nodeSpan node
      has c = any (S.member c . S.map fst . fst) chain
      flags = [ "patsyn" | has "PatSynBind" ] ++ [ "deriv" | has "HsDerivingClause" || has "DerivDecl" ]
      dataTy' | S.member ("DataDecl", "TyClDecl") anns || S.member ("DataFamInstD", "InstDecl") anns
                  = maybe dataTy Just (declared node)
              | otherwise = dataTy
  forM_ idents $ \(n, ctxs) -> do
    putRow ([ "occ", src ] ++ nameCols n
            ++ [ show (srcSpanStartLine s), show (srcSpanStartCol s)
               , intercalate "," (S.toList (S.fromList (map ctx (S.toList ctxs))))
               , role (map fst chain), top, unwords flags, show (nameUnique n) ])
    when (any isConDecl (S.toList ctxs)) $
      putRow [ "con", src, show (srcSpanStartLine s), show (srcSpanStartCol s)
             , maybe "" qual dataTy', qual n ]
  when (S.member ("HsDerivingClause", "HsDerivingClause") anns) $
    putRow [ "deriv", src, show (srcSpanStartLine s), maybe "" qual dataTy'
           , intercalate "," (map qual (typeUses node)) ]
  when (S.member ("DerivDecl", "DerivDecl") anns) $
    putRow [ "sderiv", src, show (srcSpanStartLine s), intercalate "," (map qual (typeUses node)) ]
  when (S.member ("ConPat", "Pat") anns) $ conPat src top ancestors node
  when (any (`S.member` anns) [("ConDeclH98", "ConDecl"), ("ConDeclGADT", "ConDecl")]) $
    putRow [ "condecl", src, spanFull s, intercalate "," (map qual (declaredHere isConDecl node)) ]
  when (S.member ("HsConDeclRecField", "HsConDeclRecField") anns) $
    putRow [ "fielddecl", src, spanFull s, intercalate "," (map qual (declaredHere (isField RecFieldDecl) node)) ]
  when (S.member ("HsFieldBind", "HsFieldBind") anns) $
    putRow [ "fieldbind", src, spanFull s
           , intercalate "," (map qual (declaredHere (\c -> isField RecFieldAssign c || isField RecFieldMatch c) node)) ]
  mapM_ (walk src top chain dataTy') (nodeChildren node)

sourceInfo :: HieAST a -> Maybe (NodeInfo a)
sourceInfo = M.lookup SourceInfo . getSourcedNodeInfo . sourcedNodeInfo

-- The Name a declaration node declares as a data type (a child's
-- identifier in a DataDec context), or the family a data instance names.
declared :: HieAST TypeIndex -> Maybe Name
declared node = listToMaybe $
  [ n | c <- node : nodeChildren node, Just i <- [sourceInfo c]
      , (Right n, d) <- M.toList (nodeIdentifiers i), Decl DataDec _ <- S.toList (identInfo d) ]
  ++ [ n | c <- nodeChildren node, Just i <- [sourceInfo c]
         , (Right n, d) <- M.toList (nodeIdentifiers i), isTcOcc (nameOccName n), Use `S.member` identInfo d ]

-- Every type-namespace Name used in a subtree.
typeUses :: HieAST TypeIndex -> [Name]
typeUses node = S.toList . S.fromList $ go node
  where
    go n = [ x | Just i <- [sourceInfo n], (Right x, d) <- M.toList (nodeIdentifiers i)
               , isTcOcc (nameOccName x), Use `S.member` identInfo d ]
           ++ concatMap go (nodeChildren n)

-- A constructor pattern: the constructor and the shape of each argument.
conPat :: FilePath -> String -> [(S.Set (String, String), RealSrcSpan)] -> HieAST TypeIndex -> IO ()
conPat src top ancestors node = case con of
  Nothing -> pure ()
  Just (c, cspan) ->
    let args = [ a | a <- kids, nodeSpan a /= cspan ]
        isRec = any (\a -> annOf a ("HsFieldBind", "HsFieldBind") || null (annsOf a) && fieldIn a) args
        form | isRec = "record"
             | any (\a -> nodeSpan a < cspan) args = "infix"
             | otherwise = "prefix"
        s = nodeSpan node
    in putRow [ "conpat", src, show (srcSpanStartLine s), show (srcSpanStartCol s), qual c, form
              , intercalate ";" (if isRec then concatMap recArg args else map patKind args), top
              , clauseKind, maybe "" spanFull clauseSpan, clauseCtx, unwords guardFlags ]
  where
    kids = sortOn nodeSpan (nodeChildren node)
    -- the innermost clause the pattern belongs to (an equation or an
    -- alternative, a guard or statement, a pattern binding), what holds
    -- that clause, and whether a lazy or an or-pattern lies between
    names = S.map fst
    isClause a = any (`S.member` names a) ["Match", "BindStmt", "PatBind"]
    (below, rest) = break (isClause . fst) ancestors
    (clauseKind, clauseSpan) = case rest of
      ((a, sp) : _) -> (intercalate "/" (filter (`elem` ["Match", "BindStmt", "PatBind"]) (S.toList (names a))), Just sp)
      [] -> ("none", Nothing)
    clauseCtx = case [ a | (a, _) <- drop 1 rest, not (S.null a), not (S.member "MG" (names a)) ] of
      (a : _) -> intercalate "/" (S.toList (names a))
      [] -> ""
    guardFlags = [ "lazy" | any (S.member "LazyPat" . names . fst) below ]
                 ++ [ "or" | any (S.member "OrPat" . names . fst) below ]
    selfCon = [ (n, nodeSpan node) | Just i <- [sourceInfo node], (Right n, d) <- M.toList (nodeIdentifiers i)
                                   , isDataOcc (nameOccName n), Use `S.member` identInfo d ]
    childCon = [ (n, nodeSpan k) | k <- kids, null (annsOf k), Just i <- [sourceInfo k]
                                 , (Right n, d) <- M.toList (nodeIdentifiers i)
                                 , isDataOcc (nameOccName n), Use `S.member` identInfo d ]
    con = listToMaybe (childCon ++ selfCon)
    annsOf a = maybe [] (S.toList . nodeAnnotations) (sourceInfo a)
    annOf a (c, t) = any (\x -> unpackFS (nodeAnnotConstr x) == c && unpackFS (nodeAnnotType x) == t) (annsOf a)
    fieldIn a = not (null (fieldsMatched a))
    -- a field binding: the fields it matches, and its pattern's shape
    recArg a = case fieldsMatched a of
      [f] | null (patChildren a) && annOf a ("VarPat", "Pat") -> [ f ++ at a ++ "=pun" ]
          | otherwise -> [ f ++ at a ++ "=" ++ maybe "pun" patKind (listToMaybe (patChildren a)) ]
      [] -> []
      fs -> [ f ++ at a ++ "=.." | f <- fs ]
    at a = "@" ++ show (srcSpanStartLine (nodeSpan a)) ++ ":" ++ show (srcSpanStartCol (nodeSpan a))
    fieldsMatched a = [ qual n | Just i <- [sourceInfo a], (Right n, d) <- M.toList (nodeIdentifiers i)
                               , RecField RecFieldMatch _ <- S.toList (identInfo d) ]
                      ++ concat [ fieldsMatched k | k <- nodeChildren a, null (annsOf k), not (null (fieldsOnly k)) ]
    fieldsOnly k = [ () | Just i <- [sourceInfo k], (_, d) <- M.toList (nodeIdentifiers i)
                        , RecField RecFieldMatch _ <- S.toList (identInfo d) ]
    patChildren a = [ k | k <- nodeChildren a, any (\x -> unpackFS (nodeAnnotType x) == "Pat") (annsOf k) ]

-- The shape of an argument pattern.
patKind :: HieAST TypeIndex -> String
patKind a
  | has "WildPat" = "wild"
  | has "VarPat" = case vars of
      (v : _) | take 1 v == "_" -> "uvar"
      _ -> "var"
  | has "ParPat" || has "BangPat" || has "SigPat", [k] <- patKids = patKind k
  | otherwise = "other"
  where
    anns = maybe [] (map (unpackFS . nodeAnnotConstr) . S.toList . nodeAnnotations) (sourceInfo a)
    has c = c `elem` anns
    vars = [ occNameString (nameOccName n) | Just i <- [sourceInfo a], (Right n, _) <- M.toList (nodeIdentifiers i) ]
    patKids = [ k | k <- nodeChildren a
                  , any (\x -> unpackFS (nodeAnnotType x) == "Pat") (maybe [] (S.toList . nodeAnnotations) (sourceInfo k)) ]

-- The Names a node or its children declare in a context.
declaredHere :: (ContextInfo -> Bool) -> HieAST TypeIndex -> [Name]
declaredHere p node = S.toList . S.fromList $
  [ n | c <- node : nodeChildren node
      , Just i <- [sourceInfo c], (Right n, d) <- M.toList (nodeIdentifiers i), any p (S.toList (identInfo d)) ]

isField :: RecFieldContext -> ContextInfo -> Bool
isField k (RecField k' _) = k == k'
isField _ _ = False

spanFull :: RealSrcSpan -> String
spanFull s = show (srcSpanStartLine s) ++ ":" ++ show (srcSpanStartCol s) ++ "-"
  ++ show (srcSpanEndLine s) ++ ":" ++ show (srcSpanEndCol s)

isConDecl :: ContextInfo -> Bool
isConDecl (Decl ConDec _) = True
isConDecl _ = False

-- Pattern, expression or type: the nearest annotated node decides; a node
-- annotated as both (a view pattern's expression) counts as an expression.
role :: [S.Set (String, String)] -> String
role chain = case [ ts | a <- chain, not (S.null a), let ts = S.map snd a ] of
  (ts : _) | S.member "HsExpr" ts -> "expr"
           | S.member "Pat" ts -> "pat"
           | S.member "HsType" ts || S.member "HsSigType" ts -> "type"
           | otherwise -> "other:" ++ intercalate "/" (S.toList ts)
  [] -> "none"

nameCols :: Name -> [String]
nameCols n =
  [ maybe "" (moduleNameString . moduleName) (nameModule_maybe n)
  , occNameString o
  , if isDataOcc o then "d" else if isTcOcc o then "t" else if isTvOcc o then "tv" else "v" ]
  where o = nameOccName n

qual :: Name -> String
qual n = maybe "" ((++ ".") . moduleNameString . moduleName) (nameModule_maybe n) ++ occNameString (nameOccName n)

spanText :: RealSrcSpan -> String
spanText s = show (srcSpanStartLine s) ++ "-" ++ show (srcSpanEndLine s)

ctx :: ContextInfo -> String
ctx c = case c of
  Use -> "use"
  MatchBind -> "bind"
  ValBind {} -> "bind"
  PatternBind {} -> "bind"
  TyDecl -> "tydecl"
  ClassTyDecl {} -> "classtydecl"
  Decl t _ -> "decl:" ++ case t of
    FamDec -> "fam"; SynDec -> "syn"; DataDec -> "data"; ConDec -> "con"
    PatSynDec -> "patsyn"; ClassDec -> "class"; InstDec -> "inst"
  TyVarBind {} -> "tvbind"
  RecField k _ -> "field:" ++ case k of
    RecFieldDecl -> "decl"; RecFieldAssign -> "assign"; RecFieldMatch -> "match"; RecFieldOcc -> "occ"
  IEThing t -> "ie:" ++ case t of
    Import -> "imp"; ImportAs -> "imp"; ImportHiding -> "hide"; Export -> "exp"
  EvidenceVarBind {} -> "ev"
  EvidenceVarUse -> "ev"

putRow :: [String] -> IO ()
putRow = putStrLn . intercalate "\t"
