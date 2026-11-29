{-# LANGUAGE PartialTypeSignatures, GADTs #-}
module WildcardInGADT1 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Foo a where
  Foo :: Either a _ -> Foo a
