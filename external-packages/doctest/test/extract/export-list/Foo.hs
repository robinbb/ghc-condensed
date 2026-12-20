module Foo (
-- * some heading
-- | documentation from export list
  foo
, bar
) where

import Data.Int (Int)
import Prelude (
                Num(fromInteger))

foo :: Int
foo = 23

bar :: Int
bar = 23
