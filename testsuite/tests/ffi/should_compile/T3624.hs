{-# LANGUAGE ForeignFunctionInterface #-}
module Test where

import Data.Int (Int)
import System.IO (IO)
import Prelude (Float)

foreign import ccall "path/to/foo.h foo" foo :: Int -> IO Float
