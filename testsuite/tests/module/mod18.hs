-- !!! Testing duplicate type synonyms
import Control.Monad (Monad(return))
import System.IO (IO)
type T = Int
type T = Float
