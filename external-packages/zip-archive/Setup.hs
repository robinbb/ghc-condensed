import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)
import Data.List (all, concat, filter, foldr, length, map, notElem,
                  replicate, zipWith, (++))
import Data.Maybe (Maybe(Just, Nothing))
import Data.Either (Either(Left, Right))
import Data.Bool (Bool(False, True), not, (&&))
import Data.Function (id, ($), (.))
import Data.Functor (Functor(fmap), (<$>))
import Control.Monad (Monad(return), mapM, mapM_)
import Data.Eq (Eq((==)))
import Data.Ord (Ord((<)))
import Data.Enum (Enum(fromEnum))
import Data.Int (Int)
import Data.String (String)
import Text.Show (Show(show))
import System.IO (IO, putStrLn, readFile, writeFile)
import Prelude (Double, Integer, Integral(div), Num(abs, (+)), fromIntegral,
                realToFrac, seq, (^))
import Distribution.Simple
main = defaultMain
