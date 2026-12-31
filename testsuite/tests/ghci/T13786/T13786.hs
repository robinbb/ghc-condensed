{-# LANGUAGE ForeignFunctionInterface #-}

import Prelude
foreign import ccall unsafe "hello_a" helloA :: IO ()

