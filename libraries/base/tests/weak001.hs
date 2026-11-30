import Prelude (fromInteger)
import Data.List (repeat, take)
import Data.Maybe (Maybe(Nothing))
import Data.Function (($), (.))
import Control.Monad (Monad(return, (>>), (>>=)), sequence_)
import System.IO (IO)
import Foreign
import System.Mem.Weak

kill:: Ptr a -> IO ()
kill a = do
    w <- mkWeakPtr a Nothing
    addFinalizer a $
        deRefWeak w >> return ()

main:: IO ()
main = sequence_ . take 10000 . repeat $
    mallocBytes 100 >>= kill >> return ()
