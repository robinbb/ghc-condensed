-- | Fake cabal module for local building

module Paths_shake(getDataDir, version) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Version.Extra

-- If Shake can't find files in the data directory it tries relative to the executable
getDataDir :: IO FilePath
getDataDir = pure "random_path_that_cannot_possibly_exist"

version :: Version
version = makeVersion [0,0]
