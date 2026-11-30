import Prelude  -- prelude-imports: no dump; list the names by hand
import Control.Concurrent.Async
import System.Environment
import Control.Monad
import Control.Concurrent

main = runInUnboundThread $ do
  [n] <- fmap (fmap read) getArgs
  replicateM_ n $ race (return 1) (return 2)
