{-# LANGUAGE
    CPP,
    TypeOperators,
    UndecidableInstances #-}

-- | Shim for backwards compatibility.
--
-- === Warning
--
-- This is an internal module: it is not subject to any versioning policy,
-- breaking changes can happen at any time.
--
-- If something here seems useful, please report it or create a pull request to
-- export it from an external module.

module Generic.Data.Internal.Compat
  ( readPrec1
  , Div
  ) where

import Data.Functor.Classes
import GHC.TypeLits



