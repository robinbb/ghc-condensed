{-# LANGUAGE TypeFamilies #-}

module SAKS_Fail020 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind
import Data.Proxy

type Foo2 :: () -> forall (k :: Type) -> Proxy (a :: k)
type family Foo2 d k where {}

