module T16059a where

import Prelude  -- prelude-imports: no dump; list the names by hand
import Data.Proxy (Proxy)

type Foo b = Eq b => b

f :: forall b (a :: Eq b => b). Proxy a -> Int
f _ = 27

g :: forall b (a :: Foo b). Proxy a -> Int
g _ = 42
