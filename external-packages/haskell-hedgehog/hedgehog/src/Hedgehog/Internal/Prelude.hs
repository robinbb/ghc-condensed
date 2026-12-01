{-# OPTIONS_GHC -fno-warn-duplicate-exports #-}

-- | Mostly for compatibility across different base Prelude changes.
--
module Hedgehog.Internal.Prelude (
    Semigroup(..)
  , MonadFail
  , module Prelude
  ) where

import           Data.Semigroup (Semigroup(..))

import           Prelude hiding (filter, print, map)
