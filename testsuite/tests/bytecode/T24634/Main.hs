{-# LANGUAGE TemplateHaskell #-}

module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Hello

$(mkHello)

main :: IO ()
main = hello >>= print
