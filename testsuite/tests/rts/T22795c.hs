module Main (main) where

import Prelude

import System.Posix.Internals (hostIsThreaded)

main :: IO ()
main = print hostIsThreaded
