module T15904 (main) where

import Prelude

import System.Environment

main :: IO ()
main = do
  args <- getArgs
  mapM_ putStrLn args
