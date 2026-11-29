{-# LANGUAGE MagicHash #-}

module T25976 where

import Data.Bool (Bool(False, True))
import System.IO (print)

import GHC.PrimOps (tagToEnum#)

-- Spoiler - it's all dead code since tagToEnum 3# is undefined
main = case (tagToEnum# 4# :: Bool) of
  True -> print "Dead Code"
  False -> print "Dead Code"
