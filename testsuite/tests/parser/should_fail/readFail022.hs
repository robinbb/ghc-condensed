module ShouldFail where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Prelude  -- prelude-imports: no dump; list the names by hand

-- !!! a parenthesised lhs must have at least one parameter
(a # b) = a
