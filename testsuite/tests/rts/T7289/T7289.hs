module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Control.Concurrent

foreign import ccall "showControlBits" checkfpu :: IO ()

main
 = do checkfpu
      forkOS checkfpu
