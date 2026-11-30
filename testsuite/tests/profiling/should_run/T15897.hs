import Prelude (fromInteger)
import Data.List (concat, elem, foldr, map, repeat, take, (++))
import Data.Bool (Bool(False, True), (||))
import Data.Char (Char)
import Data.Function ((.))
import Data.Eq (Eq((/=)))
import Data.Ord (Ord((<), (>)))
import Text.Read (read)
import System.IO (putStr)
import Control.Monad
import Data.IORef
import System.Environment

main = do
    [n] <- getArgs
    replicateM (read n) (newIORef [1,2,3])
