{-# LANGUAGE ForeignFunctionInterface #-}
module T16326_Fail2 where

import Prelude  -- prelude-imports: no dump; list the names by hand

foreign import ccall "blah" blah :: forall a -> a -> IO ()
