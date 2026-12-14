{-# LANGUAGE Safe #-}
{-# LANGUAGE PatternSynonyms          #-}

-----------------------------------------------------------------------------
-- |
-- Copyright   :  (C) 2014 Edward Kmett
-- License     :  BSD-style (see the file LICENSE)
-- Maintainer  :  Edward Kmett <ekmett@gmail.com>
-- Stability   :  experimental
-- Portability :  PatternSynonyms
--
-- Half-precision floating-point values. These arise commonly in GPU work
-- and it is useful to be able to compute them and compute with them on the
-- CPU as well.
----------------------------------------------------------------------------

module Numeric.Half
  ( Half(..)
  , isZero
  , fromHalf
  , toHalf
  -- * Patterns
  , data POS_INF
  , data NEG_INF
  , data QNaN
  , data SNaN
  , data HALF_MIN
  , data HALF_NRM_MIN
  , data HALF_MAX
  , data HALF_EPSILON
  , data HALF_DIG
  , data HALF_MIN_10_EXP
  , data HALF_MAX_10_EXP
  ) where

import Numeric.Half.Internal
