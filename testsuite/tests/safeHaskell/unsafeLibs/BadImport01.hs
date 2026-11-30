{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Safe #-}
-- | Import unsafe module System.IO.Unsafe to make sure it fails
module Main where

import Prelude (fromInteger)

import Data.List ((++))
import Data.Function (($))
import Control.Monad (Monad(return, (>>)))
import Data.Int (Int)
import Text.Show (Show(show))
import System.IO (IO, putStrLn)

import System.IO.Unsafe

f :: Int
f = unsafePerformIO $ putStrLn "What kind of swallow?" >> return 2

main :: IO ()
main = putStrLn $ "X is: " ++ show f

