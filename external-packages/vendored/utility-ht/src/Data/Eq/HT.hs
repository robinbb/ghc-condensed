module Data.Eq.HT where

import Data.Bool (Bool)
import Data.Eq (Eq((==)))

import Data.Function.HT (compose2, )

{-# INLINE equating #-}
equating :: Eq b => (a -> b) -> a -> a -> Bool
equating = compose2 (==)
