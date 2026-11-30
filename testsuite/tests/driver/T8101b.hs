
module A where

import Prelude (fromInteger)

import Data.Int (Int)

data ABC = A | B | C

abc :: ABC -> Int
abc x = case x of
    A -> 1
