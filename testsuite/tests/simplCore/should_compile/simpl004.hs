{-# LANGUAGE UnboxedTuples, MagicHash, BangPatterns #-}

module ShouldCompile where

import Prelude

import Data.Ix
import GHC.Exts


f ixs@(_, _) frozen# =
 let
  !_n# =
   case (
         if null (range ixs)
          then 0
          else 1
        ) of { I# x -> x }
 in
 (# frozen#, False #)
