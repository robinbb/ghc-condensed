module T14189
  (
  MyType (f,NT,MT,F)
  ) where

import Data.Int (Int)

data MyType = MT Int | NT | F { f :: Int }
