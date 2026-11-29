module Main(main) where

import Data.List (repeat, scanr)
import Data.Bool (Bool(True))
import Data.Function (($))
import System.IO (putStrLn)
import Prelude (seq)

scoreWeek = scanr (:) [] $ repeat True

main = seq scoreWeek (putStrLn "good")

