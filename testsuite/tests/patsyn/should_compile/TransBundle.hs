module TransAssociated(A(..)) where

import Prelude (fromInteger)

import Bundle (A(..))

foo = MkA 5
baz = NoA

qux (MkA x) = x
qux NoA = 0
