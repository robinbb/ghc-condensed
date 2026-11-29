module Hello (hello) where

import Prelude  -- prelude-imports: no dump; list the names by hand

foreign import ccall "hello_world" hello :: IO ()
