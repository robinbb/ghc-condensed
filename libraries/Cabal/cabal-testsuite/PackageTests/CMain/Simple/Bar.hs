{-# LANGUAGE ForeignFunctionInterface #-}
module Bar where

import Prelude  -- prelude-imports: no dump; list the names by hand

bar :: IO ()
bar = return ()

foreign export ccall bar :: IO ()
