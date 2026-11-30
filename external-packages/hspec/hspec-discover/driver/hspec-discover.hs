module Main (main) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import           System.Environment

import           Test.Hspec.Discover.Run (run)

main :: IO ()
main = getArgs >>= run
