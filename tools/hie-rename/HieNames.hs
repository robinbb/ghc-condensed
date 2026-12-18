-- Lists every identifier occurrence of the given HIE files, one TSV line
-- per occurrence, for the shadowing rewrite (rename.rb):
--   hie  src  key  occ  L C EL EC  ctx  spanfile
-- key identifies the Name within the HIE file (its unique), occ is its
-- OccName, ctx the occurrence's contexts (bind, use, field, ie, tybind,
-- other; comma-separated) and spanfile the file the span names (a
-- generated module with LINE pragmas names its grammar). Built with the
-- compiler that wrote the HIE files:
--   ghc -package ghc -o hie-names tools/hie-rename/HieNames.hs
module Main (main) where

import Prelude
import Control.Monad (forM_)
import qualified Data.Map.Strict as M
import qualified Data.Set as S
import Data.List (intercalate, nub)
import System.Environment (getArgs)
import GHC.Iface.Ext.Types
import GHC.Iface.Ext.Binary (readHieFile, hie_file_result)
import GHC.Types.Name (nameOccName, nameUnique)
import GHC.Types.Name.Occurrence (occNameString)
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
    forM_ (M.elems (getAsts (hie_asts hf))) $ \ast -> walk f (hie_hs_file hf) ast

walk :: FilePath -> FilePath -> HieAST TypeIndex -> IO ()
walk hie src node = do
  case M.lookup SourceInfo (getSourcedNodeInfo (sourcedNodeInfo node)) of
    Nothing -> pure ()
    Just ni -> forM_ [ (n, identInfo d) | (Right n, d) <- M.toList (nodeIdentifiers ni) ] $ \(n, ctxs) -> do
      let s = nodeSpan node
      putStrLn $ intercalate "\t"
        ([hie, src, show (nameUnique n), occNameString (nameOccName n)]
         ++ map show [srcSpanStartLine s, srcSpanStartCol s, srcSpanEndLine s, srcSpanEndCol s]
         ++ [intercalate "," (nub (map ctx (S.toList ctxs))), unpackFS (srcSpanFile s)])
  mapM_ (walk hie src) (nodeChildren node)

ctx :: ContextInfo -> String
ctx c = case c of
  Use -> "use"
  MatchBind -> "bind"
  ValBind {} -> "bind"
  PatternBind {} -> "bind"
  TyVarBind {} -> "tybind"
  RecField {} -> "field"
  IEThing {} -> "ie"
  _ -> "other"
