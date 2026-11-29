module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import System.Process

main
 = do (_,_,_,p) <- createProcess ((proc "main" []){ use_process_jobs = True })
      waitForProcess p >>= print
