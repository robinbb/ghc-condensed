import Control.Monad (fail, (>>=))
import Prelude (fromInteger, fromRational, negate)
import Data.List ((++))
import Data.Maybe (Maybe(Just))
import Data.Bool (Bool(False, True), (&&))
import Data.Function (($))
import Control.Monad (Monad(return, (>>)))
import Data.Eq (Eq((/=), (==)))
import Text.Show (Show(show))
import System.IO (IO, putStrLn)
import Distribution.Simple

main = defaultMain
