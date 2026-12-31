-- !!! tests for ArityErr
module TcFail where

import Prelude

data A a b = B (A a)
