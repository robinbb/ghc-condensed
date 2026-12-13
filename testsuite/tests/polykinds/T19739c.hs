module Bug where

import Data.Kind

type T :: (forall (x :: Type) -> x) -> Type -> Type
newtype T f a = MkT (f (Type -> Type) a)
