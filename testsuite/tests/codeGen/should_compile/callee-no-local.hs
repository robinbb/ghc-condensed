module Test where

import Prelude  -- prelude-imports: no dump; list the names by hand

foreign import ccall unsafe "foo" c_foo :: IO ()
