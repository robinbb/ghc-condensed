-- !!! Testing duplicate type constructors
import Control.Monad (Monad(return))
import System.IO (IO)
data T = K1
data T = K2
