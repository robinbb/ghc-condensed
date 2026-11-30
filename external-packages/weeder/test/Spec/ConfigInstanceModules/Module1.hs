module Spec.ConfigInstanceModules.Module1 where

import Data.Bounded (Bounded)
import Data.Enum (Enum)
import Text.Read (Read)
import Text.Show (Show)

data T = MkT deriving (Show, Bounded, Enum, Read)
