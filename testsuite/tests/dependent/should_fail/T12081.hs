
module T12081 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Nat = Z | S Nat

class C (n :: Nat) where
  type T n :: Nat
  f :: (a :: T n)
