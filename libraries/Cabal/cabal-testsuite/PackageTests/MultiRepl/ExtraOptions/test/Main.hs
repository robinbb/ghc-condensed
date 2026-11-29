module Main (main) where

import Prelude  -- prelude-imports: no dump; list the names by hand

#ifdef FOO
main :: IO ()
main = putStrLn "Test suite not yet implemented."
#endif
