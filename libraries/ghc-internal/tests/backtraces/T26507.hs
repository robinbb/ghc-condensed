import GHC.Internal.Classes ((==))
import GHC.Internal.Base ((>>=), (>>))
import GHC.Internal.Control.Monad.Fail (fail)
import GHC.Internal.Num (fromInteger, negate)
import GHC.Internal.Real (fromRational)
import Data.Bool (Bool(True))
import Data.Function (($))
import System.IO (IO)
import GHC.Internal.Control.Exception
import GHC.Internal.Exception.Backtrace

main :: IO ()
main = do
  setBacktraceMechanismState IPEBacktrace True
  throwIO $ ErrorCall "Throw error"
