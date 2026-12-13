module Associated1(A(..), qux, foo, baz) where

import Prelude (fromInteger)
import Prelude (error)

import BundleInternal1 (A(..))

foo = MkA 5
baz = NoA

qux (MkA x) = x
qux NoA = 0
qux _ = error "qux: unexpected argument"
