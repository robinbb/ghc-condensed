{-# LANGUAGE CPP #-}
module Basement.Compat.Semigroup
    ( Semigroup(..)
    , ListNonEmpty
    ) where

import           Data.Semigroup
import qualified Data.List.NonEmpty as LNE

type ListNonEmpty = LNE.NonEmpty
