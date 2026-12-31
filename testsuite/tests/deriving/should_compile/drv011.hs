-- !!! deriving Enum, but not Ord.
module ShouldSucceed where

import Prelude

data ABC = A | B | C deriving Enum

x = [A ..C]
