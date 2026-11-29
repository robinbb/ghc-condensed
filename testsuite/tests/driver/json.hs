{-# LANGUAGE NoEmptyCase #-}
module Foo where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.List

f1 :: a -> a
f1 x = 5

f2 x = do case () of
