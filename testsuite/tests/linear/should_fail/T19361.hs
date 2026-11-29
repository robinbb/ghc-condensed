{-# LANGUAGE LinearTypes #-}

module T19361 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Types

f :: a %(m :: Multiplicity) -> a
f x = g x

g :: a -> a
g x = x
