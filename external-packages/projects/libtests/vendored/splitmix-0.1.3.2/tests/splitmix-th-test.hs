{-# LANGUAGE TemplateHaskell #-}
module Main (main) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH.Syntax

import System.Random.SplitMix

main :: IO ()
main = print val where
    val :: Double
    val = $(runIO (newSMGen >>= \g -> return (fst (nextDouble g))) >>= lift)
