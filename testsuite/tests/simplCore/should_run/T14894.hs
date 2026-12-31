{-# OPTIONS_GHC -g1 -O #-}
import Prelude
import System.Environment
summap :: (Int -> Int) -> (Int -> Int)
summap f _ = f 10
{-# NOINLINE summap #-}

main = do
  n <- length `fmap` getArgs
  print $ summap (+ n) n
