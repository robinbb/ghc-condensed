{-# LANGUAGE TypeFamilies #-}

module T3101 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

type family F a :: Type

data Boom = Boom (forall a. a -> F a)
  deriving Show
