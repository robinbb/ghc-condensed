{-# LANGUAGE QuantifiedConstraints #-}

module T17562 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class (forall a. a b ~ a c) => C b c
