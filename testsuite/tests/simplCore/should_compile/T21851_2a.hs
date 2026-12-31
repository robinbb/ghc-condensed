module T21851_2a where

import Prelude

f :: (Num a, Show b) => a -> b -> String
{-# NOINLINE f #-}
f _ _ = "no"
{-# RULES "wombat"  f = wombat #-}

wombat :: Show b => Int -> b -> String
{-# INLINEABLE wombat #-}
wombat 0 _ = ""
wombat n y = show y ++ wombat (n-1) y
