module A where

import Data.Int (Int)

import DeprM -- here should be emitted deprecation warning

g :: Int
g = f
