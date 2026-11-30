module Main(main) where

import Control.Monad ((>>))
import Prelude (fromInteger)

import Control.Monad (Monad(return))
import Data.Int (Int)
import System.IO (IO, print)

{-# NOINLINE doStuff #-}
doStuff x = do
    print x
    return x

{-# NOINLINE main #-}
main :: IO Int
main = doStuff 42


