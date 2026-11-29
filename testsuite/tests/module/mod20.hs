-- !!! Testing duplicate members
import Control.Monad (Monad(return))
import System.IO (IO)
class C1 a where m :: a
class C2 a where m :: a