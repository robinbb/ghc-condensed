module ShouldCompile where

import Prelude (fromInteger, negate)

import Data.List ((++))
import Prelude (Num((+), (-)))

-- !!! Section precedences

-- infixl 6  +, -
-- infixr 5  ++, :

f = (++ [] ++ [])
g = (3 + 4 +)

-- prefix negation is like infixl 6.
h x = (-x -)
