{-# LANGUAGE ForeignFunctionInterface #-}

import System.IO (IO)
foreign import ccall unsafe "hello_a" helloA :: IO ()

