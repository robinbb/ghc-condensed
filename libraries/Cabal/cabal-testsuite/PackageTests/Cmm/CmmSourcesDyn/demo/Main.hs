{-# LANGUAGE CPP #-}
module Main (main) where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- Qualified due to https://gitlab.haskell.org/ghc/ghc/-/issues/19397
--
import qualified Demo (main)

main :: IO ()
main = Demo.main
