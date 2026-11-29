module A (a) where

import Data.Int (Int)
import System.IO (IO)

import B

a :: () -> IO Int
a x = b x
