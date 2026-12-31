module Main where

import Prelude

import Test.DocTest

main :: IO ()
main = doctest ["Data/Conduit.hs"]
