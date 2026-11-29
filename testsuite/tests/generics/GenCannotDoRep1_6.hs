{-# LANGUAGE DeriveGeneric       #-}

module GenCannotDoRep1_6 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Generics

-- We do not support occurrences of the type variable except as the last
-- argument: == (->) ((->) a Int) Int
data T a = T ((a -> Int) -> Int) deriving Generic1
