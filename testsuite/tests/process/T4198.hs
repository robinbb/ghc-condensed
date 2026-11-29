import Control.Monad (Monad((>>=)))
import System.IO (print)
import System.Process
import System.FilePath
main = system ("." </> "exitminus1") >>= print
