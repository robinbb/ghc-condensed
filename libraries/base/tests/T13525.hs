import Prelude
import System.Posix.Files
import System.IO

main :: IO ()
main = do
    createNamedPipe "test" accessModes
    h <- openFile "test" ReadMode
    _ <- hWaitForInput h (5 * 1000)
    return ()
