{-# LANGUAGE GADTs #-}

module T7165a where

import Prelude (fromInteger)

import Data.Bool (otherwise)
import Data.Ord (Ord((<)))
import Prelude (Double, type (~))

blah :: (dd ~ (Double, Double)) => dd -> dd
blah (ax, bx)
    | ax < bx = blah (bx, ax)
    | otherwise = (0,0)
