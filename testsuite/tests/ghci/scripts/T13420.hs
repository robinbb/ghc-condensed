{-# LANGUAGE Haskell2010 #-}
module T13420 where

import Prelude

type family F a where
  F [Int] = Bool
  F [_]   = Double
  F (_ _) = Char
