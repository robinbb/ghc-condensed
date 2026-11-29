module B where

import Prelude  -- prelude-imports: no dump; list the names by hand

import {-# SOURCE #-} A

data B = B A

g :: B -> Bool
g (B a) = f a
