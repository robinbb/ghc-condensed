{-# LANGUAGE MultiWayIf #-}

module Main where

import Prelude (fromInteger)

import Data.Bool (Bool(False, True), otherwise, (&&))
import Data.Function (($))
import Data.Eq (Eq((==)))
import Data.Ord (Ord((<)))
import System.IO (print)

x  = 10
x1 = if | x < 10 -> "< 10" | otherwise -> ""
x2 = if | x < 10 -> "< 10"
        | otherwise -> ""
x3 = if | x < 10 -> "< 10"
        | otherwise -> ""
x4 = if | True -> "yes"
x5 = if | True -> if | False -> 1 | True -> 2

x6 = if | x < 10 -> if | True -> "yes"
                       | False -> "no"
        | otherwise -> "maybe"

x7 = (if | True -> 0)

main = print $ x5 == 2 && x6 == "maybe" && x7 == 0
