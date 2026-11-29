{-# LANGUAGE GADTs, MagicHash #-}

module T12729 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts

newtype A where
   MkA :: Int# -> A

newtype B = MkB Int#
