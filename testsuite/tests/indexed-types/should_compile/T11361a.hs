{-# LANGUAGE TypeFamilies #-}

module T11361a where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

class C a where
  type F (a :: k) :: Type
  type F (x :: Type) = x    -- Not right!
