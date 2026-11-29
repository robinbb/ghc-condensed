{-# LANGUAGE DefaultSignatures #-}

module T20588c where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

class C (a :: Type) where
  meth :: a
  default meth :: Monoid a => a
  meth = mempty
