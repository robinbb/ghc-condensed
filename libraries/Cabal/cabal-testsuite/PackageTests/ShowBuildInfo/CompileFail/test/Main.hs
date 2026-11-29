module Main (main) where

import Prelude  -- prelude-imports: no dump; list the names by hand

main :: IO ()
-- Intentional typo, should fail to compile
main = putStrn "Test suite not yet implemented."
--          ^^------- missing 'L'
