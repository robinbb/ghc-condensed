
{-# LANGUAGE ImplicitParams, ImpredicativeTypes #-}

module T20654a where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Int (Int)

foo :: (?poly :: forall a. a -> a) => Int -> Int
foo x = ?poly x
