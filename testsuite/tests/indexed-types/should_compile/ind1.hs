{-# LANGUAGE TypeFamilies #-}

-- Test type families

module ShouldCompile where

import Data.Bool (Bool, not)
import Data.Function (($))

import Data.Kind (Type)

data family T a :: Type

data instance T Bool = TBool !Bool

class C a where
  foo :: (a -> a) -> T a -> T a

instance C Bool where
  foo f (TBool x) = TBool $ f (not x)
