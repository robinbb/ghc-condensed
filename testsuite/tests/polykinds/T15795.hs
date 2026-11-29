{-# LANGUAGE GADTs #-}
module T15795 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

type KindOf (a :: k) = k

data T :: forall j (a :: j). KindOf a -> Type where
  MkT :: forall k (b :: k). T b

f :: forall k (b :: k). T b
f = error "urk"
