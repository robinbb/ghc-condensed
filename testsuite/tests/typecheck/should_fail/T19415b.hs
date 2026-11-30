{-# LANGUAGE FunctionalDependencies #-}
{-# LANGUAGE UndecidableInstances #-}

module Loopy where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Int (Int)

data T a = MkT -- this needs to be poly-kinded

class Ping s t b | s -> t b where
  foo :: b -> s -> t

instance Ping (T a) (T b) Int => Ping (T a) (T b) Int where
  foo _ _ = MkT

loop = foo 'c' MkT
