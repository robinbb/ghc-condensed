{-# LANGUAGE TypeFamilies #-}

module Overlap2 where

import Prelude (fromInteger, negate)

import Data.Bool (Bool(False))
import Data.Char (Char)
import Data.Int (Int)
import Prelude (Double)

type family F a b where
  F a a = Int
  F a b = Bool

g :: F Char Double
g = False

h :: F Double Double
h = -2
