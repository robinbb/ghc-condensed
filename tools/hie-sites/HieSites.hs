-- Lists every use of the partial list functions the fork deletes (head,
-- tail, init and last of GHC.Internal.List, and the compiler's proxies in
-- GHC.Prelude.Basic) from HIE files, one TSV line per site:
--   hiefile  file  module  fn  kind  vL vC vEL vEC  aL aC aEL aEC  spanfile
-- (spanfile is the file the span names, which differs from file for a
-- generated module with LINE pragmas: a happy parser names its .y)
-- kind: app (the var applied to the argument at a*), app-fun (the same,
-- itself the function of an application: parenthesise), dollar (the var
-- is the left operand of $ and a* is the right), ie-import, ie-hiding,
-- ie-export, bare (any other use: unsaturated), apptype (a visible type
-- application: by hand), other (a binding or something else: by hand).
module Main (main) where

import Prelude
import Control.Monad (forM_, when)
import qualified Data.Map.Strict as M
import qualified Data.Set as S
import Data.List (intercalate)
import System.Environment (getArgs)
import GHC.Iface.Ext.Types
import GHC.Iface.Ext.Binary (readHieFile, hie_file_result)
import GHC.Types.Name (Name, nameModule_maybe, nameOccName)
import GHC.Types.Name.Occurrence (occNameString)
import GHC.Unit.Module (moduleName, moduleNameString)
import GHC.Types.Name.Cache (newNameCache)
import GHC.Types.SrcLoc (srcSpanFile, srcSpanStartLine, srcSpanStartCol, srcSpanEndLine, srcSpanEndCol)
import GHC.Data.FastString (unpackFS)

main :: IO ()
main = do
  files <- getArgs
  nc <- newNameCache
  forM_ files $ \f -> do
    r <- readHieFile nc f
    let hf = hie_file_result r
        src = hie_hs_file hf
        modname = moduleNameString (moduleName (hie_module hf))
    forM_ (M.elems (getAsts (hie_asts hf))) $ \ast -> walk f src modname [] ast

targetFn :: Name -> Maybe String
targetFn n = case nameModule_maybe n of
  Just m | moduleNameString (moduleName m) `elem` ["GHC.Internal.List", "GHC.Prelude.Basic"]
         , let o = occNameString (nameOccName n)
         , o `elem` ["head", "tail", "init", "last"] -> Just o
  _ -> Nothing

sourceInfo :: HieAST a -> Maybe (NodeInfo a)
sourceInfo node = M.lookup SourceInfo (getSourcedNodeInfo (sourcedNodeInfo node))

hasAnn :: String -> HieAST a -> Bool
hasAnn c node = case sourceInfo node of
  Just ni -> any (\a -> unpackFS (nodeAnnotConstr a) == c) (S.toList (nodeAnnotations ni))
  Nothing -> False

-- the identifiers of a node with their contexts, source ones only
idents :: HieAST a -> [(Name, S.Set ContextInfo)]
idents node = case sourceInfo node of
  Just ni -> [ (n, identInfo d) | (Right n, d) <- M.toList (nodeIdentifiers ni) ]
  Nothing -> []

isOp :: String -> HieAST a -> Bool
isOp o node = any (\(n, _) -> occNameString (nameOccName n) == o) (idents node)

walk :: FilePath -> FilePath -> String -> [(HieAST TypeIndex, Int)] -> HieAST TypeIndex -> IO ()
walk hiePath src modname ancestors node = do
  forM_ (idents node) $ \(n, ctxs) -> case targetFn n of
    Nothing -> pure ()
    Just fn -> report hiePath src modname ancestors node fn ctxs
  forM_ (zip [0 ..] (nodeChildren node)) $ \(i, k) -> walk hiePath src modname ((node, i) : ancestors) k

report :: FilePath -> FilePath -> String -> [(HieAST TypeIndex, Int)] -> HieAST TypeIndex -> String -> S.Set ContextInfo -> IO ()
report hiePath src modname ancestors node fn ctxs = do
  let ie = [ t | IEThing t <- S.toList ctxs ]
      vs = nodeSpan node
      emit kind arg = putStrLn (intercalate "\t" ([hiePath, src, modname, fn, kind] ++ spanCols vs ++ maybe ["", "", "", ""] spanCols arg ++ [unpackFS (srcSpanFile vs)]))
      spanCols s = map show [srcSpanStartLine s, srcSpanStartCol s, srcSpanEndLine s, srcSpanEndCol s]
  case ie of
    (Import : _) -> emit "ie-import" Nothing
    (ImportAs : _) -> emit "ie-import" Nothing
    (ImportHiding : _) -> emit "ie-hiding" Nothing
    (Export : _) -> emit "ie-export" Nothing
    [] -> when (Use `S.member` ctxs || S.null ctxs) $ case ancestors of
      ((p, 0) : rest) | hasAnn "HsApp" p, [_, arg] <- nodeChildren p ->
        let fun = case rest of
              ((g, 0) : _) | hasAnn "HsApp" g -> "app-fun"
              _ -> "app"
        in emit fun (Just (nodeSpan arg))
      ((p, 0) : _) | hasAnn "OpApp" p, [_, op, r] <- nodeChildren p, isOp "$" op -> emit "dollar" (Just (nodeSpan r))
      ((p, _) : _) | hasAnn "HsAppType" p -> emit "apptype" Nothing
      _ -> emit "bare" Nothing
