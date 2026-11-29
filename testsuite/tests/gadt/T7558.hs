{-# LANGUAGE GADTs #-}
module T7558 where

import Data.Maybe (Maybe)
import Data.Bool (Bool(True))
import Prelude (seq, type (~))

data T a b where
  MkT :: (a~Maybe b) => a -> Maybe b -> T a b

f :: T a a -> Bool
f (MkT x y) = [x,y] `seq` True

{- We get

[G] a ~ Maybe a
[W] a ~ Maybe a

We can solve the Wanted from the Given
-}