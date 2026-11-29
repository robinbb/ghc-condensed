module MyLib (getDataFileName) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import qualified Paths_datadir_test as Paths

getDataFileName :: FilePath -> IO FilePath
getDataFileName = Paths.getDataFileName
