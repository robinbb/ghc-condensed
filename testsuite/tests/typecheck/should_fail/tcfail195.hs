{-# LANGUAGE Haskell2010 #-}

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Foo a where
  Foo :: Int -> Foo (forall a. a)
