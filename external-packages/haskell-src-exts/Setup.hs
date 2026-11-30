import Control.Monad (fail, (>>))
import Prelude (fromInteger, fromRational, negate)
import Data.List (length, (++))
import Data.Tuple (uncurry)
import Data.Function (($), (.))
import Control.Monad (Monad(return, (>>=)))
import Data.Eq (Eq((==)))
import Data.String (String)
import Text.Show (Show(show))
import System.IO (IO)
import Prelude (seq)
import Distribution.Simple
main = defaultMain
