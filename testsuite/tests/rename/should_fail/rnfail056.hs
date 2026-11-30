{-# LANGUAGE Haskell2010 #-}
-- TupleSections not enabled
{-# LANGUAGE UnboxedTuples #-}

module Foo where

import Data.Eq (Eq)
import Prelude (fromInteger)

foo = (1,)

bar = (# 1, #)
