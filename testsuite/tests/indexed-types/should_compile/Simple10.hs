{-# LANGUAGE TypeFamilies #-}

module Simple10 where

import Prelude (undefined)

type family T a

foo, bar :: T a -> a
foo = undefined
bar x = foo x

