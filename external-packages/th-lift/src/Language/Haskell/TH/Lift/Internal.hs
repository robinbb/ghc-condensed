{-# LANGUAGE CPP #-}

-- | Helper functions used in code that "Language.Haskell.TH.Lift" generates.
--
-- Note: this is an internal module, and as such, the API presented here is not
-- guaranteed to be stable, even between minor releases of this library.
module Language.Haskell.TH.Lift.Internal where

import Data.String (String)
import Prelude (error)

import GHC.Exts (RuntimeRep, TYPE)

import Language.Haskell.TH.Syntax

-- | A type-restricted version of 'error' that ensures 'makeLift' always
-- returns a value of type @q 'Exp'@ (where @q@ is an instance of 'Quote'),
-- even when used on an empty datatype.
errorQuoteExp :: Quote q => String -> q Exp
errorQuoteExp = error

-- | This is a cargo-culted version of @unsafeSpliceCoerce@ from the
-- @th-compat@ library, which has been copied here to avoid incurring a library
-- dependency.
unsafeSpliceCoerce :: forall (r :: RuntimeRep) (a :: TYPE r) m. Quote m => m Exp -> Code m a
unsafeSpliceCoerce = unsafeCodeCoerce
