{-# LANGUAGE TypeFamilies #-}

module SAKS_Fail023 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind
import Data.Proxy

type C :: Type -> Constraint
class C (a :: k) where
  type F :: k -> k
