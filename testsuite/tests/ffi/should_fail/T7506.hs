module Foo where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Foreign.Ptr

-- foreign import ccall "stdio.h &putchar" c_putchar :: () -> FunPtr (Char -> IO ())
foreign import ccall "stdio.h &putchar" c_putchar :: Int -> IO ()
