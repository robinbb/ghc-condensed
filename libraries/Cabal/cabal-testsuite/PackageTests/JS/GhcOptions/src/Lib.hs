{-# LANGUAGE CPP #-}
module Lib where

import Prelude  -- prelude-imports: no dump; list the names by hand

#if defined(javascript_HOST_ARCH)
foreign import javascript foo :: IO ()
#else
foo :: IO ()
foo = putStrLn "Not JS foo"
#endif
