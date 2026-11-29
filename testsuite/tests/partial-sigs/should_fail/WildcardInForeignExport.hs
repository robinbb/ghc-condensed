{-# LANGUAGE PartialTypeSignatures, ForeignFunctionInterface #-}
module WildcardInForeignExport where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Foreign.C

foreign export ccall foo :: CInt -> _
foo = undefined
