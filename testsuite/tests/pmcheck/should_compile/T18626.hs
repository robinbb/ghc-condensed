{-# OPTIONS_GHC -fforce-recomp #-}

module Lib where

import Prelude

x :: ()
x | let y = True, y = ()

f :: Int -> ()
f _ | y = ()
  where
    y = True
