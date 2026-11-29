{-# OPTIONS_GHC -fprint-explicit-kinds #-}
module T17077 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Proxy

t :: Proxy (z :: forall k. a)
t = t
