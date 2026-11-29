{-# LANGUAGE TypeData #-}
module TDExpression where

import Prelude  -- prelude-imports: no dump; list the names by hand

type data Nat = Zero | Succ Nat

-- Not in scope: data constructor ‘Zero’
z = Zero
