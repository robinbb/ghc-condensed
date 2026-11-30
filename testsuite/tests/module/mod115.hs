-- !!! class method (re-)exportation trickery
module M where

import Prelude (fromInteger)

import Data.Int (Int)

import Mod115_B

f = m1 (1::Int)
g = m2 (2::Int)
