{-# LANGUAGE Haskell2010 #-}
-- TupleSections not enabled
{-# LANGUAGE UnboxedTuples #-}

module Foo where

import Prelude

foo = (1,)

bar = (# 1, #)
