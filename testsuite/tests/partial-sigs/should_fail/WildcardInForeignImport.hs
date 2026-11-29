{-# LANGUAGE PartialTypeSignatures, ForeignFunctionInterface #-}
module WildcardInForeignImport where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Foreign.C

foreign import ccall "sin" c_sin :: CDouble -> _
