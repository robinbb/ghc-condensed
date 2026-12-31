
module T7156 where

import Prelude

data T a = (a ~ ()) => T

f :: T a -> a
f T = ()
