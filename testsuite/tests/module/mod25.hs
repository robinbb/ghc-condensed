module ShouldFail where
-- !!! Testing bogus (or existential) type variables
import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

data T a = K a b
