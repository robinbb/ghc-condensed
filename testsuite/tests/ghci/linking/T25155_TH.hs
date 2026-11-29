module T25155_TH (foobar) where

import Prelude  -- prelude-imports: no dump; list the names by hand

foreign import ccall "foobar" foobar :: Int -> IO Int
