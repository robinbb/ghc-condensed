module B (b) where

import Prelude

{-# NOINLINE b #-}
b :: () -> IO Int
b () = return 999999999
