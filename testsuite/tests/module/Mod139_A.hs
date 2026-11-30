module Mod139_A where

import Prelude (fromInteger)

import Data.Int (Int)

data Foo = Bar

class C a where
  m1 :: a -> Int
  
instance C Int where
  m1 _ = 2

x = 'x'



