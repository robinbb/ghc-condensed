{-# LANGUAGE DeriveGeneric #-}
module Micro.Types (Tree(..)) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Generics

data Tree = Leaf | Fork Tree Tree
    deriving (Eq, Ord, Generic)

