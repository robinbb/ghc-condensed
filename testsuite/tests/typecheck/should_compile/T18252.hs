{-# LANGUAGE TypeOperators #-}
module T18252 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Type.Equality
import GHC.TypeNats

eq :: (1 + 2 ~ 3) :~: ((1 + 2) ~ 3)
eq = Refl
