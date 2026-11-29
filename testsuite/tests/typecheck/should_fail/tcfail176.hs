{-# LANGUAGE GADTs #-}

-- Newtype in GADT syntax

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

newtype Bug a where Bug :: a -> Maybe a
