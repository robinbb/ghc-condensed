{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE DeriveGeneric #-}
module T10604_bad_variable_occurrence where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Generics

newtype Fix f = In { out :: f (Fix f) }
  deriving Generic1
