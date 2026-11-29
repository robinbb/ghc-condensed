{-# LANGUAGE ForeignFunctionInterface, CPP #-}
-- Test the LANGUAGE pragma
module ShouldCompile where

import Data.Int (Int)
import System.IO (IO)

#if 1
foreign import ccall "foo" foo :: Int -> IO Int
#endif
