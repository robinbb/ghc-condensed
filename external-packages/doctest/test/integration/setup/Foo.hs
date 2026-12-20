module Foo where

import Data.Int (Int)
import Prelude (
                Num(fromInteger))

-- $setup
-- >>> let x = 23 :: Int

-- |
-- >>> x + foo
-- 65
foo :: Int
foo = 42
