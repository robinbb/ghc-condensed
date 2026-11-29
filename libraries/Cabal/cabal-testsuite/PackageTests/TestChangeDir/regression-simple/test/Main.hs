module Main (main) where

import Prelude  -- prelude-imports: no dump; list the names by hand

main :: IO ()
main = readFile "do-i-exist.txt" >>= print
