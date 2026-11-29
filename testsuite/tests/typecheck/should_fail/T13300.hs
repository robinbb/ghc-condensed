{-# LANGUAGE GADTs #-}
module T13300 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data W where
  WI :: Int
  WD :: Double

data Superblock
  = A { f :: W }
  | B { f :: W }
