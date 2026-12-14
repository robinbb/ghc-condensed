import Control.Monad ((>>), (>>=))
import Prelude (fromInteger)
import Control.Monad (Monad(return))
import Prelude (Num((*)))
import System.Posix.Files
import System.IO

main :: IO ()
main = do
    createNamedPipe "test" accessModes
    h <- openFile "test" ReadMode
    _ <- hWaitForInput h (5 * 1000)
    return ()
