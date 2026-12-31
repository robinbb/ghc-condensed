{-# OPTIONS_GHC -fno-worker-wrapper #-}

module Test where

import Prelude

f :: Int -> Int
f n = n+1
{-# NOINLINE f #-}
