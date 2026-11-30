-- | Fake cabal module for local building

module Paths_js_flot where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Version
import System.Directory
import System.FilePath


getDataFileName :: FilePath -> IO FilePath
getDataFileName x = do
    dir <- getCurrentDirectory
    return $ dir </> "javascript" </> x

version :: Version
version = Version [0,8,3] []
