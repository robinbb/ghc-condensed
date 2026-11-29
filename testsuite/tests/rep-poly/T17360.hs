{-# LANGUAGE UnliftedNewtypes #-}
module T17360 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts

newtype Id (a :: TYPE r) = Id a

foo :: forall r (a :: TYPE r). Id a -> Id a
foo x = x
