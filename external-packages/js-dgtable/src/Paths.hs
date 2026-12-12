-- | Fake cabal module for local building

module Paths_js_dgtable(getDataFileName, version) where

import Prelude  -- prelude-imports: no dump; list the names by hand
import qualified Data.List.NonEmpty as NE

import Data.Version
import System.Directory
import System.FilePath
import Text.ParserCombinators.ReadP


getDataFileName :: FilePath -> IO FilePath
getDataFileName x = do
    dir <- getCurrentDirectory
    return $ dir </> "javascript" </> x

version :: Version
-- can't write a literal Version value since in GHC 7.10 the versionsTag field is deprecated
version = (maybe (error "head: empty list") NE.head . NE.nonEmpty) $ [v | (v,"") <- readP_to_S parseVersion "0.5.2"] ++ error "version, failed to parse"
