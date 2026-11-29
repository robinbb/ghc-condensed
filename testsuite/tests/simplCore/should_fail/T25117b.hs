module T25117b where

import Prelude  -- prelude-imports: no dump; list the names by hand

f :: Num a => a -> a
f = f

-- We don't allow old-form multiple type ascriptions
{-# SPECIALISE forall . f :: Int->Int, Float->Float #-}
