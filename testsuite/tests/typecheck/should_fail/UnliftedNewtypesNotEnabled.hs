{-# LANGUAGE MagicHash #-}

module UnliftedNewtypesNotEnabled
  ( Baz(..)
  ) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts (Int#)

newtype Baz = Baz Int#
