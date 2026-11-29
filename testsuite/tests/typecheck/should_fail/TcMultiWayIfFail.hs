{-# LANGUAGE MultiWayIf #-}

module TcMultiWayIfFail where

import Data.Bool (Bool(False, True), otherwise)
import Data.Int (Int)

x1 = if | True      -> 1 :: Int
        | False     -> "2"
        | otherwise -> [3 :: Int]

