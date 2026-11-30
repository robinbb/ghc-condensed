{-# LANGUAGE TemplateHaskell #-}
module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Tuple.Solo
import Data.Tuple.Solo.TH (tupE)

main :: IO ()
main = print $ MkSolo 'x' == $(tupE [[| 'x' |]])
