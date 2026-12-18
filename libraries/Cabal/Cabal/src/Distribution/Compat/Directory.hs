{-# LANGUAGE CPP #-}

module Distribution.Compat.Directory
  ( listDirectory
  , makeAbsolute
  , doesPathExist
  ) where


import System.Directory as Dir hiding (doesPathExist)
import System.Directory (doesPathExist)



