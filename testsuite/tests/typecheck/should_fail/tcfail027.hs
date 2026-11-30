-- !!! tests for CycleErr in classes
module TcFail where

import Data.Eq ((==))
import Prelude (fromInteger)

import Data.List (null)
import Data.Bool (Bool(False, True), (&&))
import Data.Int (Int)

class (B a) => A a where
 op1 :: a -> a

class (A a) => B a where
 op2 :: a -> a -> a
