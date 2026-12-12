{-# LANGUAGE TypeFamilies #-}

module T4099 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Maybe (Maybe)
import Data.Int (Int)
import Prelude (error)

type family T a

foo :: a -> T a -> Int
foo _x = error "urk"

bar1 :: b -> T b -> Int
bar1 _a x = foo (error "urk") x

bar2 :: b -> Maybe b -> Int
bar2 _a x = foo (error "urk") x
