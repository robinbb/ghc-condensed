{-# LANGUAGE ForeignFunctionInterface #-}
module B042stub.C where

import Control.Monad (Monad(return))
import System.IO (IO)

foreign export ccall foo :: IO ()
foo :: IO ()
foo = return ()
