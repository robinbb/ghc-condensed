{-# LANGUAGE Trustworthy #-}
{-# LANGUAGE TemplateHaskellQuotes #-}
{-# LANGUAGE CPP #-}
{-# LANGUAGE ConstraintKinds #-}
{-# LANGUAGE MagicHash #-}

module Language.Haskell.TH.Lift
  ( Lift(..)
  , Q
  , Code
  , Quote
  , Exp
  -- * Compatibilty shims
  , defaultLiftTyped
  , liftAddrCompat
  , liftIntCompat
  ) where

import Data.Function (($))
import Control.Applicative (Applicative(pure))
import Data.Word (Word)
import Prelude (Integer)

import GHC.Exts (Int(..))
import Data.Word (Word8)
import Foreign.ForeignPtr (ForeignPtr)
import GHC.Internal.TH.Lift
import GHC.Internal.TH.Syntax
#if __GLASGOW_HASKELL__ >= 915
import GHC.Internal.TH.Monad
#endif


-- Quote and Code are introduced in GHC-9.0/template-haskell-2.17
-- If we are using an older version, it is basically synonymous with 'Q'

-- | Convert an implementation of 'lift' into one for 'liftTyped'.
defaultLiftTyped :: (Lift a, Quote m) => a -> Code m a
defaultLiftTyped x = unsafeCodeCoerce (lift x)
-- template-haskell >= 2.17

-- | A compatibility shim for lifting an 'Addr#' value.
liftAddrCompat :: Quote m => ForeignPtr Word8 -> Word -> Word -> m Exp
liftAddrCompat fptr off len =
     pure $ LitE $ BytesPrimL $ Bytes fptr off len

-- | A compatibility shim for lifting an 'Int' value without triggering bugs with rebindable syntax.
liftIntCompat :: Quote m => Integer -> m Exp
liftIntCompat n = pure $ AppE (ConE 'I#) (LitE (IntPrimL n))
