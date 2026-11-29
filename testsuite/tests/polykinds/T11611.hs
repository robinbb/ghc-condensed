{-# LANGUAGE StandaloneDeriving, TypeOperators, GADTs #-}

module T11611 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data A a where
  A :: A (a:as) -> a -> A as

deriving instance Show a => Show (A a)
