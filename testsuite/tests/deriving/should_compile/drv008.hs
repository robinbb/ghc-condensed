-- !!! deriving Ix on d. type with nullary constructors
module ShouldSucceed where

import Data.Eq (Eq)
import Data.Ord (Ord)
import Text.Show (Show)

import Data.Ix

data AD = A | B | C | D deriving (Show, Ord, Eq, Ix)

