{-# OPTIONS_GHC -fdefer-type-errors #-}

module RepPolyDeferred where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts

foo :: forall rep (a :: TYPE rep). a -> a
foo bndr_a = bndr_a
