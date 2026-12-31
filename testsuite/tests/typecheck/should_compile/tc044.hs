-- once produced a bug, here as regression test

module ShouldSucceed where

import Prelude

f _ | otherwise = ()

