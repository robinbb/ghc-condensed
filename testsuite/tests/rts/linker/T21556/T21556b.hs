{-# LANGUAGE ForeignFunctionInterface #-}

import Prelude  -- prelude-imports: no dump; list the names by hand
import Foreign.C.Types

foreign import ccall unsafe "hello" hello :: CInt -> IO ()

main = hello 42
