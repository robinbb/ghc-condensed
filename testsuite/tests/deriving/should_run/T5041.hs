{-# LANGUAGE MagicHash #-}

module Main where

import Data.Int (Int)
import Text.Read (Read, read)
import Text.Show (Show)
import System.IO (print)

data T = T1# | T2# Int deriving( Read, Show )

foo :: [T]
foo = read "[ T1#, T2# 4, T2# 5 ]"
main = print foo

