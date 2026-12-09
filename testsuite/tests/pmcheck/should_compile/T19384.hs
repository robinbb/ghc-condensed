
-- Pattern match checking is broken for overloaded rationals currently.

module T15646a where


import Data.Eq ((==))

import Data.Eq (Eq)
import Data.Ratio (Rational)
import Prelude (Fractional(fromRational, recip), Num((+), (*), abs, signum, fromInteger, negate))
import Prelude (error)

foo_small :: ()
foo_small = case 2e2 :: Rational of
  2e1 -> () -- redundant
  2e2 -> ()

-- Large exponents are handled differently so we have an extra check.
foo :: ()
foo = case 2e102 :: Rational of
  2e101 -> () -- redundant
  2e102 -> ()

-- Any literal of type T will desugar to the same value MkT.
-- Eg. (1.0 :: T) == MkT
data T = MkT deriving Eq
instance Num T where
  (+) = error "+: not implemented"
  (*) = error "*: not implemented"
  abs = error "abs: not implemented"
  signum = error "signum: not implemented"
  fromInteger = error "fromInteger: not implemented"
  negate = error "negate: not implemented"
instance Fractional T where
  fromRational _ = MkT
  recip = error "recip: not implemented"

bar :: ()
bar = case 2e102 :: T of
  2e101 -> () -- not redundant, pattern evaluates to MkT
  2e102 -> () -- redundant, pattern also evaluates to MkT
  _ -> error "bar: unexpected value"

baz :: ()
baz = case 2e1 :: T of
  2e1 -> () -- not redundant, pattern evaluates to MkT
  2e2 -> () -- redundant, pattern also evaluates to MkT
  _ -> error "baz: unexpected value"
