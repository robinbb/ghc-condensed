{-# LANGUAGE ForeignFunctionInterface #-}
module Main where

import Prelude (fromInteger)

import Data.Int (Int)
import System.IO (IO)
import Prelude (error)

-- !!! test for uncaught exception

foreign export ccall foo :: Int -> IO Int
foreign import ccall safe "foo" foo_imported :: Int -> IO Int

foo n = error "wurble"

main = foo_imported 3
