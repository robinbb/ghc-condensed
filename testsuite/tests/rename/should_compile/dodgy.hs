module Dodgy where

import Prelude
import DodgyA (X(..))

-- the import is the test: X(..) of a data family brings the instance
-- constructors along, so it is not a dodgy import, which is an error here;
-- an unused import is an error too
_x :: X Int
_x = X1 True
