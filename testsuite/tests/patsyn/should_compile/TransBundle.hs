module TransAssociated(A(..), qux, foo, baz) where

import Prelude (fromInteger)
import Prelude (error)

import Bundle (A(..))

foo = MkA 5
baz = NoA

qux (MkA x) = x
qux NoA = 0
qux _ = error "qux: unexpected argument"
