module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.SysTools.BaseDir

main :: IO ()
main = findToolDir "/" >>= print
