module T20200a where

import Data.List (map)
import Data.Maybe (Maybe(Just))
import Data.Bool (Bool, (||))
import Data.Function (($))
import Data.Int (Int)

import qualified Data.Map.Strict as Map

f :: [Maybe (Int, Bool)]
f = map Just
     $ Map.keys
     $ Map.fromListWith (||) []
