module Main where

import Prelude

import System.Directory

main :: IO ()
main = do
  createDirectory "foo"
  createDirectory "foo"
