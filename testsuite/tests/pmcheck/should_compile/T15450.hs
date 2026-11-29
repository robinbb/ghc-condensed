{-# LANGUAGE EmptyCase #-}
{-# LANGUAGE GADTs #-}

module T15450 where

import Data.Bool (Bool(True))
import Data.Int (Int)
import Prelude (undefined, type (~))

f :: (Int ~ Bool) => Bool -> a
f x = case x of {}

g :: (Int ~ Bool) => Bool -> a
g x = case x of True -> undefined
