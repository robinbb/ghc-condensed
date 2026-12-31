{-# LANGUAGE EmptyCase #-}

module T15450 where

import Prelude

f :: (Int ~ Bool) => Bool -> a
f x = case x of {}

g :: (Int ~ Bool) => Bool -> a
g x = case x of True -> undefined
