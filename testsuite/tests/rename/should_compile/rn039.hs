{-# OPTIONS -fwarn-name-shadowing #-}
module Main (main) where

import Data.Eq ((==))
import Prelude (fromInteger, negate)

import System.IO (IO, print)
import Prelude (Num((-)))  -- in scope on purpose: the warning below is about it

-- !!! test shadowing of a global name

g = 42 - 1 where f -1 = -1  -- shadows (-), probably by accident!

main :: IO ()
main = print g

_h = 3 - 2  -- a use of the imported (-), which g's where clause shadows
