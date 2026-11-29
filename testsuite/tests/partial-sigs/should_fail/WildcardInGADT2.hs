{-# LANGUAGE PartialTypeSignatures, GADTs #-}
module WildcardInGADT2 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Foo a where
  Foo :: (Eq a, _) => Maybe a -> Foo a
