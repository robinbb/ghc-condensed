module SpecMultipleTysMono where

import Data.Bool (Bool, not)

-- NB: this program should be rejected starting from GHC 9.18.
-- See GHC ticket #25540.

foo :: Bool -> Bool
foo = not

{-# SPECIALISE foo :: Bool -> Bool, Bool -> Bool #-}
