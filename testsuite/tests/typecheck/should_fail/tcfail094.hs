{-# LANGUAGE GHC2021 #-}


module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- This nonsense tickled a missing-kind-check error in ghc5.00.2

type A = Int 1



