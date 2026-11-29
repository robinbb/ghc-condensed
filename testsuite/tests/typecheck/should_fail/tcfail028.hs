-- !!! tests for ArityErr
module TcFail where

import Data.List (null)
import Data.Bool (Bool(False, True), (&&))
import Data.Int (Int)

data A a b = B (A a)
