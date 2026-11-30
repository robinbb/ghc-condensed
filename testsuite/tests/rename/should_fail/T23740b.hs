{-# LANGUAGE RequiredTypeArguments #-}

module T23740b where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Prelude (id, Int)

f :: id -> Int
f _ = 10