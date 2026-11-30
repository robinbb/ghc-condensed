import Data.Eq ((==))
import Control.Monad (fail, (>>))
import Prelude (fromInteger, fromRational, negate)
import Data.List (concat, (++))
import Data.Maybe (Maybe(Just, Nothing))
import Data.Function (($))
import Data.Functor ((<$>))
import Control.Monad (Monad((>>=)))
import Control.Applicative (Applicative((<*>)))
import Data.String (String)
import Data.Semigroup (Semigroup((<>)))
import System.IO (FilePath, IO)
import Distribution.Simple
main = defaultMain
