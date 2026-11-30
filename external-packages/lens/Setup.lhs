\begin{code}
module Main (main) where
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)
import Data.List (all, map, null)
import Data.Maybe (Maybe(Just, Nothing))
import Data.Either (Either)
import Data.Bool (Bool, not, (&&))
import Data.Function (($), (.))
import Data.Functor (Functor, (<$>))
import Control.Monad (Monad)
import Data.Eq (Eq((==)))
import Data.Enum (Enum(fromEnum))
import Data.Int (Int)
import Data.String (String)
import Text.Show (Show(show))
import System.IO (IO)
import Prelude (Double, Integer, Num, even)
import Distribution.Simple (defaultMain)
main :: IO ()
main = defaultMain
\end{code}
