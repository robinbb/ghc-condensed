{-# LANGUAGE NamedFieldPuns #-}

module T14307 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data A = A { field :: Int }
data B = B { field :: Int }

f :: B -> Int
f (C { field }) = field
