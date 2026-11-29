module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Control.Concurrent
import System.Environment

main :: IO ()
main = do (str:time:_) <- getArgs
          putStrLn str
          threadDelay (read time)
          return ()
