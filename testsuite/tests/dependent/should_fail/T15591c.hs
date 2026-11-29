{-# LANGUAGE TypeFamilies #-}

module T15591c where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Proxy
import Data.Kind

class C3 (a :: Type) (b :: Proxy a) (c :: Proxy b) where
  type T5 c a
