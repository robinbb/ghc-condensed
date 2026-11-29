--
-- Helper module for mod102.hs
--
module Mod102_AuxA where

import Data.Bool (Bool)
import Data.Int (Int)

class ClassA a where
  methA :: Int  -> a
  methB :: Bool -> a

