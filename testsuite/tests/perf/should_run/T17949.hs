module Main where

import Prelude (fromInteger)

import Text.Show (Show(show))
import System.IO (IO)

import Debug.Trace

main :: IO ()
main = do
  traceEventIO (show [0..1234567])
