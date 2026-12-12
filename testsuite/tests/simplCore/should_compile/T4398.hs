{-# OPTIONS_GHC -fno-warn-redundant-constraints #-}

module T4398 where

import Data.Bool (Bool(True))
import Data.Ord (Ord((<)))

{-# RULES "suspicious" forall (x :: a) y. f (x :: Ord a => a) y = g x y  #-}

{-# NOINLINE f #-}
f :: a -> a -> Bool
f _x _y = True

g :: Ord a => a -> a -> Bool
g = (<)

