module Main where

import Data.Eq ((==))
import Prelude (fromInteger)

import Data.List (cycle, take)
import Control.Applicative (Applicative(pure))
import Data.Int (Int)
import Data.String (String)
import System.IO (IO, putStrLn)
import Prelude (Num((-)))

import System.IO.Unsafe
import Control.Monad

main :: IO ()
main = do
  foo "test" 10

foo :: String -> Int -> IO ()
foo x n = go n
  where
    oops = unsafePerformIO (putStrLn "Once" >> pure (cycle x))

    go 0 = return ()
    go n' = do
      -- `oops` should be shared between loop iterations
      let p  = take n' oops
      let !_ = unsafePerformIO (putStrLn p >> pure ())
      go (n'-1)
