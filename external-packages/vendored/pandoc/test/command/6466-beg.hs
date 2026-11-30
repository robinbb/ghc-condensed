import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)
import Data.Either (Either(Left, Right))
import Data.Function (($), (.))
import System.IO (FilePath, IO)
want :: Int
want = 42

-- DO NOT WANT this; right bound is exclusive

-- DO NOT WANT the below
doNotWant :: Int
doNotWant = 999
