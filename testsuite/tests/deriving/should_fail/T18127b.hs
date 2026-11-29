{-# LANGUAGE DeriveGeneric #-}
module T18127b where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Generics

data T1 = MkT1 (forall a. a) deriving (Eq, Generic)
data T2 a = MkT2 (Show a => a) deriving (Eq, Generic)
