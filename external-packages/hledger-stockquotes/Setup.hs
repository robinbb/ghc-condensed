import Control.Monad (fail)
import Prelude (fromInteger, fromRational, negate)
import Data.List (concatMap, lines, map, null, (++))
import Data.Maybe (Maybe(Just, Nothing), maybe)
import Data.Either (Either(Left, Right), either)
import Data.Tuple (fst)
import Data.Bool (Bool(False, True), not)
import Data.Function (const, ($), (.))
import Data.Functor (Functor(fmap), (<$>))
import Control.Monad (Monad(return, (>>), (>>=)), mapM_)
import Control.Applicative (Applicative((<*>)))
import Data.Eq (Eq((==)))
import Data.String (String)
import Data.Semigroup (Semigroup((<>)))
import Text.Show (Show)
import System.IO (FilePath, IO, putStrLn)
import Prelude (Integer, Num((+)))
import Distribution.Simple


main = defaultMain
