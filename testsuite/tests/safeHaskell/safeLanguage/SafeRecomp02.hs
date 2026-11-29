module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import SafeRecomp02_A

f :: Int
f = 1

main :: IO ()
main = putStrLn $ show $ f + g

