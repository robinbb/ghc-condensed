module Main where

import Control.Monad ((>>))

import System.IO (IO)

import System.Directory

main :: IO ()
main = do
  createDirectory "foo"
  createDirectory "foo"
