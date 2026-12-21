{-# LANGUAGE PackageImports #-}

module Main (main) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import "my-package-a" LibB (someFuncB)
-- my-package-b, the re-exported module's own package, is a dependency too
import "my-package-b" LibB ()
--import LibB (someFuncB)

main :: IO ()
main = print someFuncB
