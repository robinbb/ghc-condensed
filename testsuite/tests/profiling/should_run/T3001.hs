
-- This caused 6.10.1 to segfault when run with +RTS -hb
-- trac #3001

module Main (main) where

import Prelude (fromInteger)

import Data.List (replicate)
import Data.Function (($))
import System.IO (IO, print)

main :: IO ()
main = print $ replicate 40000 'x'
