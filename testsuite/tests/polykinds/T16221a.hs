{-# LANGUAGE ExistentialQuantification #-}

module T16221a where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

data SameKind :: k -> k -> Type
data T2 a = forall k (b :: k). MkT2 (SameKind a b) !Int

