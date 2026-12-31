{-# LANGUAGE ForeignFunctionInterface #-}
module B042stub.C where

import Prelude

foreign export ccall foo :: IO ()
foo :: IO ()
foo = return ()
