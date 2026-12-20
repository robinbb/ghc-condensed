module Foo (
  foo
, bar
) where

import Data.Int (Int)
import Prelude (
                Num(fromInteger))

-- $foo named chunk foo

-- $bar
-- named chunk bar

foo :: Int
foo = 23

bar :: Int
bar = 23
