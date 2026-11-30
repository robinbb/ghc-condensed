module Main where

import Prelude (fromInteger)

import Data.Int (Int)
import System.IO (print)
import Prelude (Num((+)))

import TcRun038_B( Foo(..), bar )

instance Foo Int where
  op x = x+1

main = print (bar (3::Int))
