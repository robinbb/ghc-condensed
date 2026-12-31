{-# OPTIONS_GHC -Wno-redundant-constraints #-}

module T4398 where

import Prelude

{-# RULES "suspicious" forall (x :: a) y. f (x :: Ord a => a) y = g x y  #-}

{-# NOINLINE f #-}
f :: a -> a -> Bool
f _x _y = True

g :: Ord a => a -> a -> Bool
g = (<)

