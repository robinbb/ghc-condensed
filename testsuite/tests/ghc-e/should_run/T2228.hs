import Control.Monad ((>>))
import Control.Monad (Monad((>>=)))
import System.IO
main = do
  hGetBuffering stdin >>= print
  hGetBuffering stdout >>= print
