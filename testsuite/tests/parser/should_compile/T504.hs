module Bug where

-- regression test for #504:
-- the pragma start and end sequences can both start in column 1
-- without parse error

import Data.Eq ((==))
import Prelude (fromInteger)
import Prelude (error)

{-# RULES
  "foo" forall x. foo (foo x) = foo x
#-}

foo 1 = 1
foo _ = error "foo: unexpected argument"
{-# NOINLINE foo #-}
