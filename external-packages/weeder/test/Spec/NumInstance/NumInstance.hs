module Spec.NumInstance.NumInstance where

import Prelude (Num((+), (*), (-), abs, signum, fromInteger), error)

data Modulo2 = Zero | One

instance Num Modulo2 where
  (+) = add
  -- the rest is never called
  (*) = error "*: not implemented"
  (-) = error "-: not implemented"
  abs = error "abs: not implemented"
  signum = error "signum: not implemented"
  fromInteger = error "fromInteger: not implemented"

-- add should not be detected as unused
add :: Modulo2 -> Modulo2 -> Modulo2
add One One = Zero
add Zero n = n
add n Zero = n

two :: Modulo2
two = One + One
