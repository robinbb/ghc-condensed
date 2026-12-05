{-# LANGUAGE UnboxedTuples, MagicHash, BangPatterns #-}

module ShouldCompile where

import Prelude (fromInteger)

import Data.List (null)

import Data.Ix
import GHC.Exts


f ixs@(_, ix_end) frozen# =
 let
  !_n# =
   case (
         if null (range ixs)
          then 0
          else 1
        ) of { I# x -> x }
 in
 (# frozen#, False #)
