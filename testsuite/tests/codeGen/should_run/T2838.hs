{-# LANGUAGE MagicHash, UnboxedTuples #-}
module Main(main,complement) where

import Prelude

import GHC.Base

complement (I# _) = I# (word2Int# (int2Word# (4294967295#) `xor#` int2Word# (-1#)))

main = print (complement (-1))
