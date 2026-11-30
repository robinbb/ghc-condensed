-- Test for bug #1219, F/B rule for take was too strict
import Control.Monad (fail, (>>=))
import Data.List (map, take)
import Data.Function (const)
import Text.Read (read)
import System.IO (print)
import Prelude (undefined)
import System.Environment
main = do
 (n:_) <- getArgs
 print (map (const 'x') (take (read n) (undefined:undefined)))
