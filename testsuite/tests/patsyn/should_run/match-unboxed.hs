{-# LANGUAGE PatternSynonyms, MagicHash #-}
module Main where

import Prelude (fromInteger)

import System.IO (print)

import GHC.Base

pattern P1 <- 0#
pattern P2 <- 1#

f :: Int# -> Int#
f P1 = 42#
f P2 = 44#
f _ = error "f: unexpected argument"

g :: Int# -> Int
g P1 = 42
g P2 = 44
g _ = error "g: unexpected argument"

main = do
    print $ I# (f 0#)
    print $ I# (f 1#)
    print $ g 0#
    print $ g 1#
