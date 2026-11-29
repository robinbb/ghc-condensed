{-# LANGUAGE TypeAbstractions #-}

module T22560_fail_d where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

data T @k (a :: k)     -- No SAKS