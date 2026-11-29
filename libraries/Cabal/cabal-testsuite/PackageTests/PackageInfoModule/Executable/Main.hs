module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import PackageInfo_PackageInfoModule (version)

main :: IO ()
main = do
  print version
