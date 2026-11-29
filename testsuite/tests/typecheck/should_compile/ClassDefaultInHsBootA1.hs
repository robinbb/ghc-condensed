{-# LANGUAGE TypeFamilies #-}
{-# LANGUAGE AllowAmbiguousTypes #-}
-- Analogous to module Class from tests/backpack/should_compile/bkp58.bkp
module ClassDefaultInHsBootA1 where

import Data.Int (Int)
import Text.Show (Show)

class Show (T x) => C x where
  type T x
  type T x = Int
  def :: T x
