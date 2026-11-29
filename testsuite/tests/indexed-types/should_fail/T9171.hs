{-# LANGUAGE TypeFamilies #-}

module T9171 where
import Data.Int (Int)
import Prelude (undefined)
data Base

type family GetParam (p::k1) (t::k2) :: k3

type instance GetParam Base t = t

foo = undefined :: GetParam Base (GetParam Base Int)
