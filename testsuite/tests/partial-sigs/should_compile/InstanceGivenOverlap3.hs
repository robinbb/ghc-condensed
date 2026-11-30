{-# LANGUAGE PartialTypeSignatures #-}

module InstanceGivenOverlap3 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Eq (Eq)

f :: Eq [a] => a -> _
f x = x
