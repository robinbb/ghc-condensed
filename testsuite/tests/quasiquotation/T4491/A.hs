
module A where

import Prelude

import Data.Data

data Foo = Foo Int
  deriving (Show, Data)
