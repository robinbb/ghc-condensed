module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand
import PkgA (pkgA)
import PkgB (pkgB)

main :: IO ()
main = putStrLn (pkgA ++ pkgB)
