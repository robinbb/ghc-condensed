module Main where
import Prelude  -- prelude-imports: no dump; list the names by hand
import Q
-- p is a dependency so that --constraint selects the instance of q
import P ()
main = print q
