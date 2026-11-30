module Main where
import Control.Monad ((>>=))
import Prelude (fromInteger)
import Data.List (length, (++))
import Data.Bool (otherwise)
import Data.Functor ((<$>))
import Data.Ord (Ord((<)))
import Data.Int (Int)
import Text.Show (Show(show))
import System.IO (IO, print)
import Prelude (error)
import T27845b_Lib (outer)
import System.Environment (getArgs)

{-# NOINLINE mkArg #-}
mkArg :: Int -> Int
mkArg n | n < 0     = n
        | otherwise = error ("boom " ++ show n)

main :: IO ()
main = do
  n <- length <$> getArgs
  let x = mkArg n
  print (length (outer (x, x) n))
