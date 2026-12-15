module T22471 where

import Prelude (fromInteger)

import Data.Int (Int)
import Prelude (Num((+)))

foo :: (forall a. [a] -> Int) -> Int
foo len = len [1,2,3] + len "abc"
{-# NOINLINE foo #-}

plus1 :: Int -> Int
plus1 n = n + 1
{-# NOINLINE plus1 #-}

{-# RULES "foo" forall (f :: forall a. [a] -> Int).
                foo (\xs -> plus1 (f xs)) = plus1 (plus1 (foo f)) #-}


