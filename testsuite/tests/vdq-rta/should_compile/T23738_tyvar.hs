{-# LANGUAGE RequiredTypeArguments #-}

module T23738_tyvar where

import Prelude (type (~))

import Data.Kind (Type)

checkEq :: forall a b -> (a ~ b) => ()
checkEq (type _) (type _) = ()

result :: forall k. forall (f :: k -> Type) (t :: k) -> f t -> ()
result (type f) (type t) _ =
  checkEq
  {- type syntax: -} (type (f t))
  {- term syntax: -}       (f t)