{-# LANGUAGE ForeignFunctionInterface #-}
module Test where

import Prelude

foreign import ccall "path/to/foo.h foo" foo :: Int -> IO Float
