{-# LANGUAGE PatternSynonyms #-}

module T11727 where

import Data.Eq ((==))
import Prelude (fromInteger)

import Data.Int (Int)

pattern A,B :: Int
pattern A = 5
pattern B = 5
