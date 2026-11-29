-- !!! deriving Enum on d. type with nullary constructors
module ShouldSucceed where

import Data.Enum (Enum)

data AD = A | B | C | D deriving (Enum)
