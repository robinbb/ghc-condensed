{-# LANGUAGE TypeApplications #-}

module T12529 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Int (Int)

f = p @Int
