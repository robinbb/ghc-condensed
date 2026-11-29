module Foo where

import Prelude  -- prelude-imports: no dump; list the names by hand

x :: IO Int
x = return 5

f :: IO Int
f = do x
       return 3
