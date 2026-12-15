-- This rule has a type error on the LHS
module T24026a where

import Prelude (fromInteger)

import Data.Bool (Bool)
import Data.Int (Int)

{-# RULES "f" forall (x :: Bool). f x = 0 #-}

f :: Int -> Int
f _x = 0
{-# NOINLINE f #-}
