-- Made GHC 5.02.2 go into a loop when doing the
-- context inference for deriving.  It only happened with
-- the -fglasgow-exts flag (it didn't diverge without),
-- so hopefully a flexible context is the relevant feature.

module ShouldFail where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Text.Show (Show)

data Empty a = E
newtype Id a = I a
newtype Pair v w a = P ((v a), (w a))
type Square a = Square_ Empty Id a
data Square_ v w a =
        End (v (v a))
      | Zero (Square_ v (Pair w w) a)
      | One (Square_ (Pair v w) (Pair w w) a) deriving Show
