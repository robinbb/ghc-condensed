{-# OPTIONS_GHC -Wincomplete-patterns -fforce-recomp #-}

module Lib where

import Data.Bool (Bool(True))
import Data.Int (Int)

x :: ()
x | let y = True, y = ()

f :: Int -> ()
f _ | y = ()
  where
    y = True
