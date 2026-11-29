{-# LANGUAGE MagicHash #-}

import Control.Monad (Monad(return))
import Data.Eq (Eq)
import Data.Ord (Ord)
import Data.String (String)
import GHC.Exts

data TestData = First Int Double String Int Int Int Int
              | Second Char# Int# Word# Double#
              | Third TestData TestData TestData TestData
              deriving (Eq, Ord)

main = return ()
