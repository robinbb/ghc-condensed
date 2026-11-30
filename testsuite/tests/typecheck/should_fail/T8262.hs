{-# LANGUAGE MagicHash #-}

module T8262 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Maybe (Maybe(Just))

foo x = Just (1#)
