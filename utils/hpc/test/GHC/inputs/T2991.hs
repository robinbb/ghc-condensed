module Main where
-- Test that there are actually entries in the .mix file for an imported
-- literate module
import Prelude  -- prelude-imports: no dump; list the names by hand

import T2991LiterateModule ()  -- the .mix entries of the imported module are the test
main = return ()
