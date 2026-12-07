
-- !!! Test monomorphism + RULES

module ShouldCompile where

-- This example crashed GHC 4.08.1.
-- The reason was that foobar is monomorphic, so the RULE 
-- should not generalise over it.

import Data.Eq ((==))
import Prelude (fromInteger)
import Prelude (error)

{-# NOINLINE [1] foo #-}
foo 1 = 2
foo _ = error "foo: unexpected argument"
{-# NOINLINE [1] bar #-}
bar 0 = 1
bar _ = error "bar: unexpected argument"

foobar = 2

{-# RULES
  "foo/bar" foo bar = foobar
 #-}


