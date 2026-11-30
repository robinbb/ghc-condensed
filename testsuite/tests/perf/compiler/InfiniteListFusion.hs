module Main where

import Prelude (fromInteger)

import Data.List (sum, take)
import Data.Bool (Bool)
import Data.Function (($))
import Data.Eq (Eq((==)))
import Data.Enum (Enum(succ))
import Data.Int (Int)
import System.IO (IO, print)
import Prelude (Integral(mod), (^))

import qualified GHC.Data.List.Infinite as Inf

main :: IO ()
main = print $ sum $ take (2^16) $ Inf.toList $ Inf.filter isEven $ Inf.iterate succ (0 :: Int)

isEven :: Integral a => a -> Bool
isEven n = 0 == mod n 2
