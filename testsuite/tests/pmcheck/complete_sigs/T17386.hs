{-# OPTIONS_GHC -fforce-recomp #-}
{-# LANGUAGE PatternSynonyms #-}
module Lib where

data B = T | F
pattern P :: B
pattern P = T

f :: B -> ()
f P = ()

pattern Q :: B
pattern Q = T

g :: B -> ()
g Q = ()
