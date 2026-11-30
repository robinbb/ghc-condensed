{-# LANGUAGE TypeFamilies #-}

module Overlap1 where

import Prelude (fromInteger)

import Data.Bool (Bool(False))
import Data.Char (Char)
import Data.Int (Int)

type family F a where
  F Int = Int
  F a = Bool

g :: F Int
g = 5

h :: F Char
h = False
