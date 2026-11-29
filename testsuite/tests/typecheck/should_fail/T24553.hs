module T24553 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)
import GHC.Exts

type Foo :: Type -> forall r. TYPE r -> Type
newtype Foo m a = MkFoo ()

type Bar = Foo :: forall r. Type -> TYPE r -> Type
