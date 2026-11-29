module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

foreign import ccall "power3" power3 :: Int -> Int

main = print $ power3 4
