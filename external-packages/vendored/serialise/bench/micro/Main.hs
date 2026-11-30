{-# LANGUAGE CPP          #-}
{-# LANGUAGE BangPatterns #-}
module Main
  ( main -- :: IO ()
  ) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import           Criterion.Main (defaultMain, bgroup)

import qualified Micro        as Micro
import qualified SimpleVersus as Versus

--------------------------------------------------------------------------------

-- A simple driver, for running every set of benchmarks.
main :: IO ()
main = defaultMain
  [ bgroup "micro"  Micro.benchmarks
  , bgroup "versus" Versus.benchmarks
  ]
