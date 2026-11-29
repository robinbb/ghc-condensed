module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.RTS.Flags.Experimental (DebugFlags (..), getDebugFlags)

main :: IO ()
main = print . ipe =<< getDebugFlags
