{-# LANGUAGE TypeFamilies #-}

module VisFlag3 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C (hk :: forall k. k -> k) where
  type F (hk :: forall k -> k -> k)
