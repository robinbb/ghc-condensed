-- Stupid glue for "cabal test"
-- http://stackoverflow.com/a/31214045/364875

import Prelude  -- prelude-imports: no dump; list the names by hand
import System.Exit
import System.Process

main = do
  result <- system "./test-parseargs.sh"
  case result of
    ExitSuccess -> return ()
    _ -> exitFailure
