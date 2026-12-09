{-# LANGUAGE GeneralizedNewtypeDeriving #-}
{-# LANGUAGE StandaloneDeriving #-}
{-# LANGUAGE TypeFamilies #-}
module T14728a where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Functor.Identity
import Data.Kind

class C (a :: Type) where
  type T a (x :: a) :: Type
  type U z :: a

instance C () where
  type T () '() = Bool
  type U z = '()

deriving instance C (Identity a)

f :: T (Identity ()) ('Identity '())
f = True
