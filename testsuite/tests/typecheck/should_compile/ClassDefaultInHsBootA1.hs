{-# LANGUAGE AllowAmbiguousTypes #-}
-- Analogous to module Class from tests/backpack/should_compile/bkp58.bkp
module ClassDefaultInHsBootA1 where

import Prelude

class Show (T x) => C x where
  type T x
  type T _ = Int
  def :: T x
