{-# OPTIONS_GHC -F -pgmF happy #-}
module Main where

import Prelude

a :: String
a = "0000"

main :: IO ()
main = putStrLn a
