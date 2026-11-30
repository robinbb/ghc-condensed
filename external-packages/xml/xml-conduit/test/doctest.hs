module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import           Build_doctests     (flags, module_sources, pkgs)
import           Data.Foldable      (traverse_)
import           System.Environment (unsetEnv)
import           Test.DocTest       (doctest)

main :: IO ()
main = do
    traverse_ putStrLn args
    doctest args
  where
    args = flags ++ pkgs ++ module_sources
