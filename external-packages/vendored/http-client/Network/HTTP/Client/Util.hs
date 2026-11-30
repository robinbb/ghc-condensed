{-# LANGUAGE OverloadedStrings #-}
module Network.HTTP.Client.Util
    ( readPositiveInt
    ) where

import Control.Monad ((>>), (>>=))
import Prelude (fromInteger)

import Data.Maybe (Maybe(Just))
import Data.Function (($))
import Data.Ord (Ord((>=)))
import Data.Int (Int)
import Data.String (String)

import Text.Read (readMaybe)
import Control.Monad (guard)

-- | Read a positive 'Int', accounting for overflow
readPositiveInt :: String -> Maybe Int
readPositiveInt s = do
  i <- readMaybe s
  guard $ i >= 0
  Just i
