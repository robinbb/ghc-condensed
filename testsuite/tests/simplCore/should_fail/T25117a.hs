module T25117a where

import Prelude  -- prelude-imports: no dump; list the names by hand

f :: Ord a => a -> a
f = f

{-# SPECIALISE let x = 2 in f x #-}
