{-# LANGUAGE TypeOperators #-}
module T18252a where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Type.Equality
import GHC.TypeNats

eq :: (a ~ b ~ c) :~: ()
eq = Refl
