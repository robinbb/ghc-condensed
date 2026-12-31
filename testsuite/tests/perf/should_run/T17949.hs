module Main where

import Prelude

import Debug.Trace

main :: IO ()
main = do
  traceEventIO (show [0..1234567])
