
module T4007 where

import Prelude (fromInteger)

import Data.List (replicate)
import Control.Monad (sequence_)
import System.IO (IO, putStrLn)

f :: IO ()
f = sequence_ (replicate 10 (putStrLn "yes"))
