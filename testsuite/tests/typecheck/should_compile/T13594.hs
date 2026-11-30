{-# LANGUAGE BangPatterns #-}
{-# LANGUAGE GADTs #-}

module Bug where

import Prelude (fromInteger)

import Prelude (Integer, type (~))

x :: forall a b. (a ~ Integer, b ~ Integer) => (a, b)
!x = (1, 2)
