{-# LANGUAGE DeriveTraversable #-}

module T9069 where

import Prelude

data Trivial a = Trivial a
   deriving (Functor,Foldable,Traversable)