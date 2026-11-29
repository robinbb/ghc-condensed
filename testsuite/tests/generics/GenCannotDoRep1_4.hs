{-# LANGUAGE DeriveGeneric       #-}

module GenCannotDoRep1_4 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Generics

-- We do not support contravariant occurrences of the type variable
data T a = T (a -> Int) deriving Generic1
