{-# LANGUAGE ForeignFunctionInterface #-}

module Main where

import System.IO (IO)

foreign import ccall "global.h printx"
  c_printx :: IO ()

main = do
  c_printx
