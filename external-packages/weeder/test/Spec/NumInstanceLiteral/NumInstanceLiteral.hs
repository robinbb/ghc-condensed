module Spec.NumInstanceLiteral.NumInstanceLiteral where

import Prelude (Num(fromInteger, (+), (*), (-), abs, signum), error)

data Modulo1 = Zero

-- $fNumModulo1 should not be detected as unused
instance Num Modulo1 where
  fromInteger _ = Zero
  -- the rest is never called
  (+) = error "+: not implemented"
  (*) = error "*: not implemented"
  (-) = error "-: not implemented"
  abs = error "abs: not implemented"
  signum = error "signum: not implemented"

zero :: Modulo1
zero = 0 -- no evidence usage here at all in the HieAST (9.4.4 and 9.6.1)
