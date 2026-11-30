{-# OPTIONS_GHC -Wincomplete-patterns -Woverlapping-patterns #-}
{-# LANGUAGE PatternSynonyms #-}

module Lib where

import Prelude (fromInteger)

import Data.Eq (Eq)
import Data.Int (Int)
import Prelude (error)

data Boolean = F | T
  deriving Eq

pattern TooGoodToBeTrue :: Boolean
pattern TooGoodToBeTrue = T
{-# COMPLETE F, TooGoodToBeTrue #-}

catchAll :: Boolean -> Int
catchAll F               = 0
catchAll TooGoodToBeTrue = 1
catchAll _               = error "impossible"
