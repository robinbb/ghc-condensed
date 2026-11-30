module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Test.DocTest (doctest)

main :: IO ()
main = do
  doctest ["src/Data/Ini/Config.hs", "-XOverloadedStrings", "-isrc"]
