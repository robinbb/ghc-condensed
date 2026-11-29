-- These two declarations get their derived instances
-- in two different ways

module ShouldCompile where

import Data.Eq (Eq)
import Data.Int (Int)

newtype Bar = Bar Int deriving Eq
data    Baz = Baz Bar deriving Eq
