module Foo where

import Data.Int (Int)

type family Foo a

type instance Foo Int = Int
