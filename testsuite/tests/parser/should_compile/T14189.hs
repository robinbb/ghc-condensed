module T14189
  (
  MyType (f,NT)
  ) where

import Data.Int (Int)

data MyType = MT Int | NT | F { f :: Int }
