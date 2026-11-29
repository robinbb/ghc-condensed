module Main (main) where

import System.IO (IO, print)

import B (foo)

main :: IO ()
main = print foo
