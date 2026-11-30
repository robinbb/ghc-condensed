{-# LANGUAGE RequiredTypeArguments #-}

module T22326_fail_notInScope where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Int (Int)

x = notInScope (type Int)
