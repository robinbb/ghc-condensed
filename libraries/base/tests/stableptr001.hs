
module Main where

import Control.Monad ((>>=), (>>))
import Prelude (fromInteger)

import Control.Monad (Monad(return), mapM)
import System.IO (IO, print)
import Prelude (Integer, Num((+)))

import Foreign

-- simple test for building/dereferencing stable ptrs

main
  = do  l <- mapM newStablePtr [1..100000]
        sum <- stable_sum l
        print sum

stable_sum :: [StablePtr Integer] -> IO Integer
stable_sum [] = return 0
stable_sum (x:xs)
  = do  x'  <- deRefStablePtr x
        freeStablePtr x
        xs' <- stable_sum xs
        return (x' + xs')
