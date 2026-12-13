{-# LANGUAGE TemplateHaskell #-}
module T15437 where

import Prelude  -- prelude-imports: no dump; list the names by hand
import Data.Int (Int)
import Data.Proxy (Proxy(Proxy))

import T15437A

f :: Int
f = $$(foo (Proxy :: Proxy Int))
