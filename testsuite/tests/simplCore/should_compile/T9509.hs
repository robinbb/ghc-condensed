module T9509 (main) where

import Prelude (fromInteger)

import Control.Monad (Monad((>>=)))
import Data.Int (Int)
import System.IO (print)

import T9509a

main = foo (5 :: Int) >>= print
