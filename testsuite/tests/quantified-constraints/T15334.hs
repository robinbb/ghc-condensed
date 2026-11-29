{-# LANGUAGE QuantifiedConstraints #-}

module T15334 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C m a
class D m a

f :: (forall a. Eq a => (C m a, D m a)) => m a
f = undefined
