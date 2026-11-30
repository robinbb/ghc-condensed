
module GHC.Internal.Wasm.Prim (
  -- * User-facing 'JSVal' and related utilities
  JSVal (..),
  freeJSVal,
  mkWeakJSVal,

  -- * 'JSString' and conversion from/to Haskell 'String'
  JSString (..),
  fromJSString,
  toJSString,

  -- * Exception types related to JSFFI
  JSException (..),
  WouldBlockException (..),

  -- * Is JSFFI used in the current wasm module?
  isJSFFIUsed
) where

import GHC.Internal.Classes ((==))
import GHC.Internal.Control.Monad ((>>=), (>>))
import GHC.Internal.Control.Monad.Fail (fail)
import GHC.Internal.Num (fromInteger, negate)
import GHC.Internal.Real (fromRational)

import GHC.Internal.Wasm.Prim.Flag
import GHC.Internal.Wasm.Prim.Types
