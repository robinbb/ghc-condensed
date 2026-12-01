
module A where

import Data.Int (Int)
import Text.Show (Show)

import Data.Data

data Foo = Foo Int
  deriving (Show, Data, Typeable)
