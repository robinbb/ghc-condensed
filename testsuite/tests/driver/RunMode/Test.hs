module Test (test) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import System.Environment

test :: IO ()
test = do
  print =<< getArgs
