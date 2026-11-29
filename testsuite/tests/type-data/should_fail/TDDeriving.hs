{-# LANGUAGE TypeData #-}
module TDDeriving where

import Prelude  -- prelude-imports: no dump; list the names by hand

type data Nat = Zero | Succ Nat
    deriving (Eq)
