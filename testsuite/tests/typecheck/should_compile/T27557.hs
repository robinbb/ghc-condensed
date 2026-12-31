{-# LANGUAGE RequiredTypeArguments #-}

module RequiredTypeArgumentsMkSymCo where

import Prelude

import Data.Kind (Type)

f :: forall a . forall (b :: Type) -> b -> a -> a
f _ _ = id
{-# INLINE f #-}
