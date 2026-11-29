import Data.List (concat, drop, filter, foldl, length, reverse, take, (++))
import Data.Maybe (Maybe(Just, Nothing), maybe)
import Data.Bool (Bool(True), otherwise)
import Data.Function (($), (.))
import Data.Functor (Functor(fmap), (<$>))
import Control.Monad (Monad(return, (>>), (>>=)), mapM)
import Data.Eq (Eq((/=), (==)))
import Data.String (String)
import Text.Show (Show(show))
import System.IO (FilePath, IO, putStr)
import Prelude (Num((-)))
import Distribution.Simple
main = defaultMain
