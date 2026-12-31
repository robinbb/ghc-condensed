{-# LANGUAGE QuantifiedConstraints #-}

module T20582 where

import Prelude

f :: (forall a. Ord (m a), forall a. Semigroup a => Eq (m a)) => m Int
f = f
