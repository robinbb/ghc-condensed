{-# OPTIONS_GHC -Wno-inline-rule-shadowing #-}
module Bug where

import Data.Eq ((==))
import Prelude (fromInteger)
import Prelude (error)

foo 1 = 2
foo _ = error "foo: unexpected argument"
bar 0 = 1
bar _ = error "bar: unexpected argument"

-- regression test for #505:
-- the following rule should not case a panic

{-# RULES
  "foo/bar" foo bar = foobar
 #-}

foobar = 2
