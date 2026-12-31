
module NewTyCo1 where

import Prelude

data family T a
newtype instance T Int = TInt Int

foo :: T Int -> Int
foo (TInt n) = n
