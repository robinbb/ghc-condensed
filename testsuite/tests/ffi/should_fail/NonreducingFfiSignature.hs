{-# LANGUAGE ForeignFunctionInterface #-}
{-# LANGUAGE TypeFamilies #-}
{-# LANGUAGE UnliftedFFITypes #-}

module NonreducingFfiSignature (c_pow) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Foreign.C.Types (CDouble(..))
import Data.Kind (Type)

type family Foo (x :: Type)

foreign import ccall "math.h pow"
  c_pow :: CDouble -> CDouble -> Foo Int
