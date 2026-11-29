module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

foreign import ccall "power2" power2 :: Int -> Int

main = print $ power2 4
