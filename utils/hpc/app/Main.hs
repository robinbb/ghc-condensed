module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import System.IO (IO)

import qualified Trace.Hpc.Main as HPC

main :: IO ()
main = HPC.main
