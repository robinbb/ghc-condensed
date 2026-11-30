module T20289 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Int (Int)

import T20289_A ( A, mkA )
import Data.Coerce ( coerce )

newtype Box = Box Int

aInt :: A Int
aInt = mkA 3

aBox :: A Box
aBox = coerce aInt
