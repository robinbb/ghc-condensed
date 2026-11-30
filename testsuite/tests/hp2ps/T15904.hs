module T15904 (main) where

import Control.Monad ((>>=))

import Control.Monad (mapM_)
import System.IO (IO, putStrLn)

import System.Environment

main :: IO ()
main = do
  args <- getArgs
  mapM_ putStrLn args
