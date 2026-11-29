module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- This one made GHC fall over on implication constraints
-- Silly, but one more test does no harm

import Text.Printf

phex :: a -> b
phex x = printf "0x%x" x
