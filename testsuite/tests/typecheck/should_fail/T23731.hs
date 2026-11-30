{-# LANGUAGE RoleAnnotations #-}

module T23731 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Eq (Eq)
import Data.Ord (Ord)
import Data.Int (Int)

import Data.Monoid (Sum(..))
import Data.Coerce (coerce)

type role Foo nominal
data Foo a = Foo a
  deriving (Ord, Eq)

foo :: Foo Int
foo = coerce (Foo (10 :: Sum Int))
