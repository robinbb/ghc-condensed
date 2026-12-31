module Ghci025C (f, g, h) where

import Prelude

import Ghci025D

g x = f x + 1

h x = x `div` 2

data C = C {x :: Int}

-- C and x stay unexported; these instances use them (an unused name is an error here).
instance Eq C where
  C a == C b = a == b
instance Show C where
  show c = show (x c)
