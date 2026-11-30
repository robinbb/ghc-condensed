module Main where

import Control.Monad ((>>))
import Prelude (fromInteger)

import Data.List (length)
import Data.Function (($), (.))
import Data.Int (Int)
import System.IO (IO, print)

-- Main.hs
import GHC.Stack

main :: IO ()
main = do
  foo 23 42
  (`foo` 23) 42

foo :: HasCallStack => Int -> Int -> IO ()
foo _ _ = print (length . getCallStack $ callStack)
