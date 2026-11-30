module Spec.ConfigInstanceModules.Module2 where

import Data.Bounded (Bounded)
import Data.Enum (Enum)
import Text.Read (Read)
import Text.Show (Show)

data T = MkT deriving (Show, Bounded, Enum, Read)
