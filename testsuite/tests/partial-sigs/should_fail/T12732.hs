module T12732 where

import Prelude

(a ... _) xs
  | a == x
  , (l, _:_) <- break (== x) xs
  = l ++ [x]
