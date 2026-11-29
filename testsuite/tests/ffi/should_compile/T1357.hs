{-# LANGUAGE ForeignFunctionInterface #-}
module T where

import System.IO (IO)

import Foreign
foreign import ccall "f" f :: FunPtr (Int -> IO ())
