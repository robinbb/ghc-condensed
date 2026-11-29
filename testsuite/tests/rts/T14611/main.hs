module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

foreign import ccall "foo" c_foo :: Int

main = print c_foo
