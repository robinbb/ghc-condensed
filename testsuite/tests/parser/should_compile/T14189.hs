module T14189
  (
  MyType (f,NT,MT,F)
  ) where

import Prelude

data MyType = MT Int | NT | F { f :: Int }
