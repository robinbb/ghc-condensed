import Control.Monad ((>>=))
import Data.Either (Either)
import Data.Function (($))
import Control.Monad (Monad(return))
import System.IO (print)
import Prelude (undefined)
import Control.Concurrent.MVar
import Control.Exception

main = do
  mv <- newMVar 'x'
  e <- try (modifyMVar mv $ \_ -> return undefined)
  let _ = e :: Either SomeException ()
  withMVar mv print -- should not hang
