module OrphansLib (g) where

-- A function with a phased pragma, for Orphans.hs's rules: a rule on a
-- function that might inline first is an error.
g :: a -> a
g x = x
{-# NOINLINE g #-}
