import Control.Monad (Monad((>>=)))
import System.IO

main = isEOF >>= print
