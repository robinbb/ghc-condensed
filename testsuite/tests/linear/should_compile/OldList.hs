{-# LANGUAGE LinearTypes #-}
{-# LANGUAGE BangPatterns #-}

{-
This is a simplified version of Data.OldList module from base.
This caused an assertion failure in earlier version of linear
types implementation.
-}

module Data.OldList where

import GHC.Base

sortBy :: forall a . (a -> a -> Ordering) -> [a]
sortBy cmp = []
  where
    _sequences (a:b:xs)
      | a `cmp` b == GT = _descending b [a]  xs
      | otherwise       = _ascending  b (a:) xs
    _sequences xs = [xs]

--    _descending :: a -> [a] -> [a] -> [[a]]
    _descending a as (b:bs)
      | a `cmp` b == GT = _descending b (a:as) bs
    _descending a as bs  = (a:as): _sequences bs

    _ascending :: a -> (forall (i :: Multiplicity) . [a] %i -> [a]) -> [a] -> [[a]]
    _ascending a as (b:bs)
      | a `cmp` b /= GT = _ascending b foo bs
      where
        foo :: [a] %(k :: Multiplicity) -> [a]
        foo ys = as (a:ys)
    _ascending a as bs   = let !x = as [a]
                          in x : _sequences bs


