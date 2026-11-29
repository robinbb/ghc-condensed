module T16059a where

import Prelude  -- prelude-imports: no dump; list the names by hand

type Foo b = Eq b => b

f :: forall b (a :: Eq b => b). Int
f = 27

g :: forall b (a :: Foo b). Int
g = 42
