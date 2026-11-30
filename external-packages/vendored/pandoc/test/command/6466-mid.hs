-- DO NOT WANT

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)
import Data.Either (Either(Left, Right))
import Data.Function (($), (.))
import System.IO (FilePath, IO)
want :: Int
want = 42

-- AVOID EXCLUSIVE RIGHT BOUND

-- DO NOT WANT
doNotWant :: Int
doNotWant = 999
