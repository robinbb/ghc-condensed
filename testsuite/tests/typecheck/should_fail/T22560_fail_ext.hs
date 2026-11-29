{-# LANGUAGE NoTypeAbstractions #-}

module T22560_fail_ext where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

data T @k (a :: k) @(j :: Type) (b :: j)