{-# Language GADTs      #-}
module T15872 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

data WHICH = OP | OPOP

data Fun :: forall (a :: WHICH). a ~ OP => Type -> Type -> Type where
  MkFun :: (a -> b) -> Fun a b
