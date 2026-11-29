{-# LANGUAGE QuantifiedConstraints #-}

module T20582 where

import Data.Eq (Eq)
import Data.Ord (Ord)
import Data.Int (Int)
import Data.Semigroup (Semigroup)

f :: (forall a. Ord (m a), forall a. Semigroup a => Eq (m a)) => m Int
f = f
