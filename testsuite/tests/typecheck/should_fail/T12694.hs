{-# LANGUAGE GADTs #-}
module T12694 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Bool (Bool)
import Data.Int (Int)
import Prelude (type (~))

f :: Bool ~ Int => a -> b
f x = x
