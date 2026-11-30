{-# LANGUAGE UndecidableInstances #-}
module T7279 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Eq (Eq)
import Text.Show (Show)

data T a = MkT

instance (Eq a, Show b) => Eq (T a)
