import Prelude (fromInteger)
import Data.Bool (otherwise)
import Data.Ord (Ord((>)))
import Data.Int (Int)
import System.IO (IO, print)
import Data.Bits ((.&.))

flags :: Int -> Int
flags x
  | x .&. 128 > 0 = 12
  | otherwise = 13
{-# NOINLINE flags #-}

main :: IO ()
main = print (flags 255)
