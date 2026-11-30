import Data.Eq ((==))
import Prelude (fromInteger, fromRational, negate)
import Data.List (concat, foldl, null, reverse, (++))
import Data.Maybe (Maybe(Just, Nothing))
import Data.Either (either)
import Data.Bool (Bool(False, True), otherwise)
import Data.Function (flip, id, ($), (.))
import Control.Monad (Monad(return, (>>), (>>=)), MonadFail(fail), mapM_)
import Data.String (String)
import Text.Read (read)
import System.IO (FilePath, IO, putStr, putStrLn)
import Distribution.Simple
main = defaultMain
