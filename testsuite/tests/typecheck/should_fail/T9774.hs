module T9774 where

import Data.Bool (Bool(True))
import System.IO (putStrLn)

import Control.Exception

foo = putStrLn (assert True 'a')
