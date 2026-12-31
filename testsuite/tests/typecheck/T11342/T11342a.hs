{-# LANGUAGE TypeOperators #-}

module T11342a where

import Prelude

import Data.Type.Equality

type A = 'a' :: Char

t :: 'x' :~: 'x'
t = Refl
