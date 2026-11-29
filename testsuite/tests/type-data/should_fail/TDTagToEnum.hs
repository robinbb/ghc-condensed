{-# LANGUAGE MagicHash #-}
{-# LANGUAGE TypeData #-}
module TDTagToEnum where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts (tagToEnum#)

type data Letter = A | B | C

f :: Letter
f = tagToEnum# 0#
