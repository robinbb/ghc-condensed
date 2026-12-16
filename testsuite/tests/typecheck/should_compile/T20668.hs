{-# LANGUAGE TypeFamilies #-}

module T20668 where

import Prelude (fromInteger)

import Prelude (undefined)

type family F a

inject :: a -> F a
inject = undefined

x = [5]

f y = [inject y, x]
