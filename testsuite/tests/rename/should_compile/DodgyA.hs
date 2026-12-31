
module DodgyA(C(..), X(..)) where

import Prelude

class C a where
  data X a

instance C Int where
  data X Int = X1 Bool
