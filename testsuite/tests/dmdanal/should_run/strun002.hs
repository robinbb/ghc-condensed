-- This showed up an "entered-absent-arg" error in 5.02.1

module Main where

import Prelude (fromInteger)

import Data.List ((++))
import Data.Bool (otherwise)
import Data.Eq (Eq((==)))
import Data.Int (Int)
import Data.String (String)
import Text.Show (Show(show))
import System.IO (print)
import Prelude (error)

is_volatile :: [Int] -> (String,Int) -> Int
is_volatile [] (destVarName, destPtr)
        = error ("Variable not found: " ++ "(" ++ (show destPtr) ++ ") " ++ destVarName)
is_volatile (a:allWrites) (destVarName, destPtr)
  | a == destPtr    = a
  | otherwise = is_volatile allWrites (destVarName, destPtr)

main = print (is_volatile [] ("hello",2))
