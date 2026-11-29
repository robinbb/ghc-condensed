{-# LANGUAGE TemplateHaskell, TypeOperators, TypeFamilies #-}

module T15362 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Nat = Zero | Succ Nat

$( [d| type family a + b where
         Maybe Zero b = b
         Succ a + b = Succ (a + b) |] )
