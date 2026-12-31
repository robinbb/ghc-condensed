
module T17648 where

import Prelude

data T a where
  A :: T Int
  B :: T Bool

f :: T Int -> ()
f A = ()
