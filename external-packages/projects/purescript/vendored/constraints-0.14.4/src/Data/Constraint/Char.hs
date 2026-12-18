{-# LANGUAGE AllowAmbiguousTypes #-}
{-# LANGUAGE TypeApplications #-}
{-# LANGUAGE ConstraintKinds #-}
{-# LANGUAGE TypeOperators #-}
{-# LANGUAGE CPP #-}
-- | Utilities for working with 'KnownChar' constraints.
--
-- This module is only available on GHC 9.2 or later.
module Data.Constraint.Char
  ( CharToNat
  , NatToChar
  , charToNat
  , natToChar
  ) where

import Data.Function (($))
import Data.Int (Int)
import Prelude (fromIntegral)

import Data.Char
import Data.Constraint
import Data.Proxy
import GHC.TypeLits
import Data.Constraint.Unsafe
import qualified GHC.TypeNats as TN

-- implementation details


magicCN :: forall c n. (Char -> Int) -> KnownChar c :- KnownNat n
magicCN f = Sub $ TN.withKnownNat (unsafeSNat @n (fromIntegral (f (charVal (Proxy @c))))) Dict

magicNC :: forall n c. (Int -> Char) -> KnownNat n :- KnownChar c
magicNC f = Sub $ withKnownChar (unsafeSChar @c (f (fromIntegral (natVal (Proxy @n))))) Dict

-- operations

charToNat :: forall c. KnownChar c :- KnownNat (CharToNat c)
charToNat = magicCN ord

-- NB: 0x10FFFF the maximum value for a Unicode code point. Calling `chr` on
-- anything greater will throw an exception.
natToChar :: forall n. (n <= 0x10FFFF, KnownNat n) :- KnownChar (NatToChar n)
natToChar = Sub $ case magicNC @n @(NatToChar n) chr of Sub r -> r
