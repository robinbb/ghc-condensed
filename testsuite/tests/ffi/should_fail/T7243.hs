module T7243 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Foreign.Ptr
foreign import ccall "wrapper" foo :: IO (FunPtr ())
