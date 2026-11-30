
{-# LANGUAGE ForeignFunctionInterface #-}
module T3807Export where

import Prelude (fromInteger)

import Control.Monad (Monad(return))
import Text.Read (read)
import System.IO (IO)
import Prelude (Num((+)))

import Foreign.C

foo :: IO CInt
foo = return (3 + read "123")

foreign export ccall foo :: IO CInt

