{-# LANGUAGE MagicHash, UnboxedTuples #-}

module T12115 where

import Prelude

f :: (# (# #), (# #) #) -> String
f = f
