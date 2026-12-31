{-# LANGUAGE BangPatterns #-}

module Bug where

import Prelude

x :: forall a b. (a ~ Integer, b ~ Integer) => (a, b)
!x = (1, 2)
