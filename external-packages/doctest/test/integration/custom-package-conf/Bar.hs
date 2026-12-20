module Bar where

import Data.Int (Int)
import Prelude (
                Num(fromInteger))

import Foo ()

-- |
-- >>> import Foo
-- >>> foo
-- 23
bar :: Int
bar = 42
