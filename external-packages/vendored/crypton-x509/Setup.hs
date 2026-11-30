import Control.Monad (fail, (>>))
import Prelude (fromInteger, fromRational, negate)
import Data.List (all, concatMap, length, map, (++), (!!))
import Data.Maybe (Maybe(Just, Nothing))
import Data.Either (Either(Left, Right), either)
import Data.Tuple (fst, snd)
import Data.Bool (Bool(False, True), not, otherwise, (&&), (||))
import Data.Function (const, id, ($), (.))
import Data.Functor ((<$>))
import Control.Monad (Monad(return, (>>=)))
import Control.Applicative (Applicative(pure, (<*>)))
import Data.Eq (Eq((/=), (==)))
import Data.Ord (Ord((<), (>)))
import Data.Enum (Enum(enumFrom, fromEnum))
import Data.Int (Int)
import Data.String (String)
import Data.Semigroup (Semigroup((<>)))
import Text.Show (Show(show))
import Prelude (Integer, Integral(div, mod), Num((*), (-)), error,
                fromIntegral, (^))
import Distribution.Simple

main = defaultMain
