{-# language MagicHash #-}
{-# language GADTSyntax #-}
{-# language UnliftedNewtypes #-}

module UnliftedNewtypesMismatchedKind where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)
import GHC.Exts

newtype T :: Type where
  MkT :: Int# -> T
