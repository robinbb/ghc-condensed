module T10516 where

import Prelude  -- prelude-imports: no dump; list the names by hand

type App f a = f a

newtype X f a = X (f a)

f :: f a -> X (App f) a
f = X
