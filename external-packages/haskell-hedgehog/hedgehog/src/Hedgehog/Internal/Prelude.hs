
-- | Mostly for compatibility across different base Prelude changes.
--
module Hedgehog.Internal.Prelude (
    Semigroup(..)
  , module Prelude
  ) where

import           Data.Semigroup (Semigroup(..))

import           Prelude hiding (filter, print, map)
