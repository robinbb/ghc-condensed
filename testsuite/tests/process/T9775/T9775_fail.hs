module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import System.Process

main
 = do (_,_,_,p) <- createProcess (proc "main" [])
      waitForProcess p >>= print
