
module Main where

import Control.Monad ((>>=))

import Data.Function (($))
import Text.Show (Show(show))
import System.IO (putStr)

import Control.Concurrent
import Control.Exception

-- Send ourselves a KillThread signal, catch it and recover.

main = do 
  id <- myThreadId
  Control.Exception.catch (killThread id) $
     \e -> putStr (show (e::SomeException))
