
{-# LANGUAGE CApiFFI #-}

module M where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Foreign.C

foreign import capi "math.h value sqrt" f :: CInt -> CInt

