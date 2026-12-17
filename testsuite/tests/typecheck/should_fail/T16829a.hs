{-# LANGUAGE GADTs #-}
{-# LANGUAGE MagicHash #-}
module T16829a where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts

newtype T :: TYPE IntRep where
  MkT :: Int# -> T
