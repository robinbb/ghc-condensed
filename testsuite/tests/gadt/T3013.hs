{-# LANGUAGE GADTs #-}
-- #3013.
-- This isn't strictly a GADT test, but it uses GADT syntax

module T3013 where

import Prelude (fromInteger)
import Prelude (error)

import Data.Int (Int)

data T where
  A, B :: T
  C :: T
  D, E :: Int -> T

f :: T -> T
f A = D 3
f _ = error "f: unexpected argument"
