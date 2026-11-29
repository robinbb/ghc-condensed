{-# LANGUAGE ExistentialQuantification #-}

-- This bogus program slipped past GHC 5.02!

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

data DS = forall a. C (a -> Int)

call (C f) arg = f arg
