{-# LANGUAGE ForeignFunctionInterface #-}

module T18072 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Foreign.C

foo :: IO CInt
foo = return 3

foreign export ccall foo :: IO CInt
