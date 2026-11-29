{-# language TemplateHaskell #-}
module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import D

main :: IO ()
main = putStrLn (show ($splc :: Int))
