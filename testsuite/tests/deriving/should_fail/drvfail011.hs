{-# LANGUAGE StandaloneDeriving #-}

module ShouldFail where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Eq (Eq)

data T a = T1 a | T2

-- This fails as we need an (Eq a) context
deriving instance Eq (T a)
