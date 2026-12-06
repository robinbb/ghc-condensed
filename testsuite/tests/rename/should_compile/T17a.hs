{-# OPTIONS_GHC -fwarn-unused-top-binds #-}

-- #17

module Temp (foo, bar, quux) where

import Prelude (fromInteger)

import Data.Int (Int)

top :: Int
top = 1

foo :: ()
foo = ()

bar :: Int -> Int
bar match = 1

quux :: Int
quux = 2
