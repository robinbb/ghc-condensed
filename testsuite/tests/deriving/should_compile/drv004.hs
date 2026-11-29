-- !!! simple example of deriving Ord and Eq simultaneously
--
module ShouldSucceed where

import Data.Eq (Eq)
import Data.Ord (Ord)
import Data.Int (Int)
import Data.String (String)
import Prelude (Double)

data Foo a b c
  = C1 a Int
  | C2 b Double
  | C3 c String
  deriving (Eq, Ord)
