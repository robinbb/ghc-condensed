{-# LANGUAGE GADTs #-}
module T12694 where

import Data.Bool (Bool)
import Data.Int (Int)
import Prelude (type (~))

f :: Bool ~ Int => a -> b
f x = x
