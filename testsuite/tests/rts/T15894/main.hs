module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

foreign import ccall "with_copysign" c_with_copysign :: Double -> Double

main = print $ c_with_copysign 8.5
