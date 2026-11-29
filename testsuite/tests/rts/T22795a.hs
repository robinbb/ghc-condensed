module Main (main) where

import System.IO (IO, print)

import System.Posix.Internals (hostIsThreaded)

main :: IO ()
main = print hostIsThreaded
