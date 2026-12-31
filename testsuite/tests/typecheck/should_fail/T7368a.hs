module T7368 where

import Prelude

import Data.Kind (Type)

newtype Bad w = Bad (forall a. (w a -> a))
-- Bad :: forall w. (forall a. w a -> a) -> Bad w

fun :: forall (f :: Type -> Type). f (Bad f) -> Bool
fun (Bad _x) = True

{-  f (Bad f) ~ Bad w
-->
    f ~ Bad
    Bad f ~ w
-}
