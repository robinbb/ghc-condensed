-- !!! buggy deriving with function type, reported by Sigbjorn Finne
module ShouldFail where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Eq (Eq)
import Data.Int (Int)

data Foo = Foo (Int -> Int) deriving Eq
