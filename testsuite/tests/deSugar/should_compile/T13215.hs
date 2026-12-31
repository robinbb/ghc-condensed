{-# LANGUAGE BangPatterns #-}
module T13215 where

import Prelude

newtype F = F Int

foo !(F {}) = ()
