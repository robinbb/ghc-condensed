
module T6123 where

import Prelude

type family Id a

cid :: a ~ Id a => a -> a
cid x = x

cundefined = cid undefined
