module Ccfail007 where

import Prelude  -- prelude-imports: no dump; list the names by hand

foreign import ccall "wrapper" f :: (Int -> Int) -> Int
