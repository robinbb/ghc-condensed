{-# LANGUAGE TypeAbstractions #-}

module T22560_fail_c where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

type Dup :: forall k j. k -> Type
data Dup @k @k (a :: k)