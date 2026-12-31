module Main where

import Prelude

import Bar () -- resolves to src/Bar.hs, which declares module Foo

main :: IO ()
main = return ()
