import Data.Eq ((==))
import Control.Monad ((>>), (>>=))
import Prelude (fromInteger)
import Data.Function (($))
import Control.Monad (Monad(return))
import Prelude (Num((+), (-)))
import Control.Exception
import Control.Concurrent

main = do
  thr <- myThreadId
  evaluate $ increase_stack 1000
  throwTo thr ThreadKilled
        `Control.Exception.catch` (\e -> case e of
                         ThreadKilled -> return ()
                         _ -> throw e)
 where
  increase_stack 0 = 1
  increase_stack n = increase_stack (n-1) + n
