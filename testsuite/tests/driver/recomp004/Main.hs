
{-# LANGUAGE ForeignFunctionInterface #-}

module Main where

import System.IO (IO)

main :: IO ()
main = foo

foreign import ccall unsafe "c.h foo" foo :: IO ()

