{-# LANGUAGE GeneralizedNewtypeDeriving #-}
module Hedgehog.Range (
  -- * Size
    Size(..)

  -- * Range
  , Range
  , origin
  , bounds
  , lowerBound
  , upperBound

  -- * Constant
  , singleton
  , constant
  , constantFrom
  , constantBounded

  -- * Linear
  , linear
  , linearFrom
  , linearFrac
  , linearFracFrom
  , linearBounded

  -- * Exponential
  , exponential
  , exponentialFrom
  , exponentialBounded
  , exponentialFloat
  , exponentialFloatFrom
  ) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import           Hedgehog.Internal.Range
