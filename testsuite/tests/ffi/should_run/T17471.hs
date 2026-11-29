{-# LANGUAGE ForeignFunctionInterface #-}
module Main where

import Control.Monad (Monad((>>=)))
import System.IO (IO, print)

import Foreign.C.Types

foreign import ccall "foo" foo :: IO CInt

main :: IO ()
main = foo >>= print
