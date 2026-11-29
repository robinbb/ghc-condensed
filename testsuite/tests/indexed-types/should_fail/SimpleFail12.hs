{-# LANGUAGE TypeFamilies #-}


module ShouldFail where

import Data.Bool (Bool)
import Data.Char (Char)
import Data.Int (Int)

import Data.Kind (Type)

type family C a :: Type
-- must fail: rhs is not a tau type
type instance C Int = forall a. [a]

