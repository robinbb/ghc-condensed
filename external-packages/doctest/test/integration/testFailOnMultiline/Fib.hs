module Fib where

import Data.Int (Int)
import Prelude (
                Num(fromInteger))

-- | The following interaction cause `doctest' to fail with an error:
--
-- >>> :{
foo :: Int
foo = 23

-- | The following interaction cause `doctest' to fail with an error:
--
-- >>>       :{
bar :: Int
bar = 23
