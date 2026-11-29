module B (b) where

import Control.Monad (Monad(return))
import Data.Int (Int)
import System.IO (IO)

{-# NOINLINE b #-}
b :: () -> IO Int
b () = return 999999999
