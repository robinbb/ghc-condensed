module Main(main) where

import System.IO (print)
import Prelude (Double)

import Numeric
import Data.Ratio

main = print ((fromRat (132874 % 23849))::Double)
