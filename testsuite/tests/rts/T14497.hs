module Main (main) where

import Data.Eq ((==))
import Control.Monad ((>>=))
import Prelude (fromInteger)

import Data.Ord (Ord((>)))
import System.IO (IO, print)
import Prelude (Integer, Num((*), (-)))

import System.Timeout

fuc :: Integer -> Integer
fuc 0 = 1
fuc n = n * fuc (n - 1)

main :: IO ()
main = do
  let x = fuc 30000
  _ <- timeout 500 (print x)
  print (x > 0)
