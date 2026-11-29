module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Foreign
import Foreign.C.Types
foreign import ccall "foo" dle :: IO CInt

main = dle >>= print
