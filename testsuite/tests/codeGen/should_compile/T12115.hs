{-# LANGUAGE MagicHash, UnboxedTuples #-}

module T12115 where

import Data.String (String)

f :: (# (# #), (# #) #) -> String
f = f
