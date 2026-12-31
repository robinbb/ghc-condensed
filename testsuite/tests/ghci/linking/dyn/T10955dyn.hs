module Main where

import Prelude

import Foreign.C.Types
foreign import ccall "bar" dle :: IO CInt

main = dle >>= print
