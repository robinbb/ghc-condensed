-- | Test-suite framework and utility functions.
module TestUtils (
    simpleMatch
  ) where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.List ((++))
import Data.Function (($))
import Data.Eq (Eq((/=)))
import Data.String (String)
import System.IO (IO, putStrLn)

import Control.Monad
import System.Exit

simpleMatch :: String -> String -> String -> IO ()
simpleMatch test expected actual =
  when (actual /= expected) $ do
    putStrLn $ "Test `" ++ test ++ "' failed!"
    putStrLn "-----------------------------"
    putStrLn $ "Expected: " ++ expected
    putStrLn "-----------------------------"
    putStrLn $ "Actual: " ++ actual
    putStrLn "-----------------------------"
    exitFailure

