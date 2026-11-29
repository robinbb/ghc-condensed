-- !!! deriving Enum, but not Ord.
module ShouldSucceed where

import Data.Enum (Enum)

data ABC = A | B | C deriving Enum

x = [A ..C]
