{-# LANGUAGE BangPatterns #-}
module T13215 where

import Data.Int (Int)

newtype F = F Int

foo !(F {}) = ()
