module Main where

import System.IO (IO)

import System.Directory

main :: IO ()
main = do
  createDirectory "foo"
  createDirectory "foo"
