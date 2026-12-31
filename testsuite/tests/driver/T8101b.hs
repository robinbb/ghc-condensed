
module A where

import Prelude

data ABC = A | B | C

abc :: ABC -> Int
abc x = case x of
    A -> 1
