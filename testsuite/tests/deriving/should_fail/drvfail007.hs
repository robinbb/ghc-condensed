-- !!! buggy deriving with function type, reported by Sigbjorn Finne
module ShouldFail where

import Prelude

data Foo = Foo (Int -> Int) deriving Eq
