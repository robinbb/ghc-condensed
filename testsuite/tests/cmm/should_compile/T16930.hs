module Main where

import Control.Monad (Monad(return))
import Data.Int (Int)
import System.IO (IO)
import Prelude (Num((+)))

a :: Int
a = 1

b :: Int
b = a + 7

main :: IO ()
main = return ()
