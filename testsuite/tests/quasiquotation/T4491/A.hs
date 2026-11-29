
module A where

import Data.Int (Int)
import Text.Show (Show)

import Data.Data
import Data.Typeable

data Foo = Foo Int
  deriving (Show, Data, Typeable)
