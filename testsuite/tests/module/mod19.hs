-- !!! Testing duplicate classes
import Control.Monad (Monad(return))
import System.IO (IO)
class C a where m :: a
class C a where m :: a
