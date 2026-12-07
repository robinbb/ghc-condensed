{-# OPTIONS_GHC -Wno-inline-rule-shadowing #-}
module Bug where

-- regression test for #504:
-- the pragma start and end sequences can both start in column 1
-- without parse error

import Data.Eq ((==))
import Prelude (fromInteger)
import Prelude (error)

{-# RULES
  "foo" foo 1 = 1
#-}

foo 1 = 1
foo _ = error "foo: unexpected argument"
