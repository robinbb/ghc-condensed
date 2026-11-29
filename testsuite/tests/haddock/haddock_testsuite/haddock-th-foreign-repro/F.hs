{-# LANGUAGE ForeignFunctionInterface #-}
module F where

import Prelude  -- prelude-imports: no dump; list the names by hand

foreign import ccall "some_c_function" c_some_c_function :: IO ()
