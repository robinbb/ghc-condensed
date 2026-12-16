module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import System.Environment
import System.IO ()
import System.Directory ()

main :: IO ()
main = do
  (_:source:target:_) <- getArgs
  let f '0' = '1'
      f c = c
  writeFile target . map f  =<< readFile source
