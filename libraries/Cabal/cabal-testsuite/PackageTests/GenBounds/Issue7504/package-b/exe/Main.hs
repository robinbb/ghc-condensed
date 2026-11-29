module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import ModuleB (getEnhancedMessage)

main :: IO ()
main = putStrLn getEnhancedMessage
