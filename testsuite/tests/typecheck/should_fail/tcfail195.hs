{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE GADTs #-}

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Foo a where
  Foo :: Int -> Foo (forall a. a)
