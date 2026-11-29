{-# LANGUAGE Safe #-}
module M_SafePkg3 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import qualified M_SafePkg2 as M2

bigInt :: Int
bigInt = M2.bigInt

