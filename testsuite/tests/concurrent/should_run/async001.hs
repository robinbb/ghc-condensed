import Control.Monad ((>>), (>>=))
import Prelude (fromInteger)
import Data.List ((++))
import Data.Function (($))
import Control.Monad (Monad(return))
import Data.Int (Int)
import Text.Show (Show(show))
import System.IO (print, putStrLn)
import Control.Exception as E
import Control.Concurrent
import System.IO.Unsafe

-- x is killed during evaluation with an asynchronous exception, but
-- nevertheless gets overwritten with 'throw ThreadKilled' because the
-- async exception is re-thrown as a synchronous exception by
-- 'onException'.

main = do
  let x :: Int
      x = unsafePerformIO $
             (do threadDelay 3000000; return 42)
             `onException` return ()

  t <- forkIO $ do _ <- evaluate x; return ()
  threadDelay 6000
  killThread t

  print x `E.catch` \e -> putStrLn ("main caught: " ++ show (e::SomeException))
