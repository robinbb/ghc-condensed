{-# LANGUAGE ForeignFunctionInterface #-}
module T where

import Prelude

import Foreign
foreign import ccall "f" f :: FunPtr (Int -> IO ())
