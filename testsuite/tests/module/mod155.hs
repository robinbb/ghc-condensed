-- !!! ambiguous re-exportation.
module M(module M) where 

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Prelude as M
id x = x
