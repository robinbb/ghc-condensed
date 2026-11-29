{-# LANGUAGE PackageImports #-}

module Main (main) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import "my-package-a" LibB (someFuncB)
--import LibB (someFuncB)

main :: IO ()
main = print someFuncB
