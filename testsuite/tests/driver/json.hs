{-# LANGUAGE NoEmptyCase #-}
module Foo where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.List

f1 :: a -> a
f1 _ = 5

f2 _ = do case () of
