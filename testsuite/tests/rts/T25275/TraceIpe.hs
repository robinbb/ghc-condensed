module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.RTS.Flags.Experimental (TraceFlags (..), getTraceFlags)

main :: IO ()
main = print . traceIpe =<< getTraceFlags
