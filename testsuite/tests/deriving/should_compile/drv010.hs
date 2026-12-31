-- !!! deriving Enum on d. type with nullary constructors
module ShouldSucceed where

import Prelude

data AD = A | B | C | D deriving (Enum)
