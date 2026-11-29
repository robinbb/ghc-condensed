module WeakTest where

import System.IO (IO)

import Foreign.C.Types

foreign import ccall weak_test :: CInt -> IO CInt
