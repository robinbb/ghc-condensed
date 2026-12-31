-- | This should not report @system-cxx-std-lib@, which has no exposed modules,
-- as an unused package.
module Main where

import Prelude

main :: IO ()
main = putStrLn "hello world"
