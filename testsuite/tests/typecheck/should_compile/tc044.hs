-- once produced a bug, here as regression test

module ShouldSucceed where

import Data.Bool (otherwise)

f _ | otherwise = ()

