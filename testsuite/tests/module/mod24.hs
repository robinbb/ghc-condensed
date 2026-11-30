module ShouldFail where
-- !!! Testing duplicate type variables
import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

data T a a = K a a
