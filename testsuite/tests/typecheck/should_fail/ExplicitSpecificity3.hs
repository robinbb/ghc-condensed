{-# LANGUAGE TypeFamilies #-}

module ExplicitSpecificity3 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

type family F {k} (a::k) :: Type
type instance F String = Int

