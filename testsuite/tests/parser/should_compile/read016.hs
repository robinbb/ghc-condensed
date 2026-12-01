-- !!! Checking that both import lists and 'hiding' lists might
-- !!! be empty.
module ShouldCompile where

import Prelude (fromInteger)

import Data.Int (Int)

import Data.Tuple  ()

x :: Int
x = 1

