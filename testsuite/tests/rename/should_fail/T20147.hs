module T20147 where

import Prelude  -- prelude-imports: no dump; list the names by hand

main = do
   print "doing things with X"
   withFile "test" $ \h -> do
   readFile h
