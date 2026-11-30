{-# OPTIONS_GHC -g1 -O #-}
import Control.Monad ((>>=))
import Prelude (fromInteger)
import Data.List (length)
import Data.Function (($))
import Data.Functor (Functor(fmap))
import Data.Int (Int)
import System.IO (print)
import Prelude (Num((+)))
import System.Environment
summap :: (Int -> Int) -> (Int -> Int)
summap f n = f 10
{-# NOINLINE summap #-}

main = do
  n <- length `fmap` getArgs
  print $ summap (+ n) n
