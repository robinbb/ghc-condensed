module Main where

import Control.Monad (Monad((>>=)))
import System.IO (IO, print)

import Foreign
import Foreign.C.Types
foreign import ccall "bar" dle :: IO CInt

main = dle >>= print
