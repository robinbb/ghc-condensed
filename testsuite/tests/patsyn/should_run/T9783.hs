{-# LANGUAGE PatternSynonyms, MagicHash #-}
module Main where

import Prelude (fromInteger)

import System.IO (print)

import GHC.Base

pattern P1 <- 0
pattern P2 <- 1

f :: Int -> Int#
f P1 = 42#
f P2 = 44#
f _ = error "f: unexpected argument"

main = do
    print $ I# (f 0)
    print $ I# (f 1)
