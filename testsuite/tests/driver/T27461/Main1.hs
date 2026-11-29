module Main where

import Control.Monad (Monad(return))
import System.IO (IO)

import Bar () -- resolves to src/Bar.hs, which declares module Foo

main :: IO ()
main = return ()
