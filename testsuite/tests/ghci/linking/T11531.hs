{-# LANGUAGE ForeignFunctionInterface #-}

import Prelude  -- prelude-imports: no dump; list the names by hand
foreign import ccall "T11531.h some_function" someFunction :: Int -> Int
