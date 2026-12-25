module Bundle(A(..), qux, foo, baz) where

import Prelude (fromInteger)

import BundleInternal (A(..))

foo = MkA 5
baz = NoA

qux (MkA x) = x
qux NoA = 0
