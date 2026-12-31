{-# LANGUAGE TypeOperators #-}

module T16074 where

import Prelude

import GHC.Types

data a :~: b where Refl :: a :~: a

foo :: TYPE a :~: TYPE b
foo = Refl
