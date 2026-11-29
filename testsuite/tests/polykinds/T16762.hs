{-# LANGUAGE GADTs #-}

module BadTelescope2 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

data SameKind :: k -> k -> Type

-- This declaration made GHC 8.10 produce a Core Lint error
data T a b where
  MkT :: forall a kx (b :: kx). SameKind a b -> T a b
