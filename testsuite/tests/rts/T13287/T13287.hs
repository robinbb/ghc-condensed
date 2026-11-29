import Control.Monad (Monad((>>=)))
import System.IO (IO, print)
import System.Environment (getArgs)

main :: IO ()
main = getArgs >>= print
