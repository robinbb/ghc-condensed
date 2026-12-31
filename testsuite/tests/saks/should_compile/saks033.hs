{-# LANGUAGE TypeApplications #-}

module SAKS_033 where

import Prelude

import Data.Kind

type C :: i -> Constraint
class C (a :: zzz) where
  type F (a :: zzz) :: Type

type T = F @Bool True
