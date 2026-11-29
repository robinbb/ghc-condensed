{-# LANGUAGE TypeOperators #-}
module T7645 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

data (+) a b = P

f :: ((+) a (a :: Type), Maybe)
f = undefined

