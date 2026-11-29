{-# OPTIONS_GHC -fplugin HomePackagePlugin #-}

-- Tests home-package plugins from OPTIONS pragma
module Main where

import System.IO (IO, putStrLn)

main :: IO ()
main = putStrLn "Hello From The Program"