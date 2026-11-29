{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE ForeignFunctionInterface #-}
module Foo where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Foreign
type X u = Ptr ()
foreign import ccall bla :: (forall u. X u) -> IO ()

