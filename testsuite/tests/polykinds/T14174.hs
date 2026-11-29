module T14174 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data T k (x :: k) = MkT

data S x = MkS (T (x Int) x)
