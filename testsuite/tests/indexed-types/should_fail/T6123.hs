{-# LANGUAGE TypeFamilies #-}

module T6123 where

import Prelude (undefined, type (~))

type family Id a

cid :: a ~ Id a => a -> a
cid x = x

cundefined = cid undefined
