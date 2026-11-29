

module ShouldCompile where

import Prelude  -- prelude-imports: no dump; list the names by hand

f :: IO ()
f = do if True then f else do
       f
       if True then f else do
       f
