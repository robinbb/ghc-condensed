import Control.Monad ((>>), (>>=))
import Prelude (fromInteger)
import Control.Monad (Monad(return))
import Prelude (Num((*)))
import System.Posix.Files
import System.IO
import System.Timeout

main :: IO ()
main = do
    createNamedPipe "test" accessModes
    h <- openFile "test" ReadMode
    hWaitForInput h (5 * 1000)
    return ()
