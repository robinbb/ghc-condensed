{-# LANGUAGE GADTs #-}
module T15116 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Proxy

data A (a :: k) where
  MkA :: A MkA


