module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Foo

main :: IO ()
main = do
  let x = incr 4
  return ()
