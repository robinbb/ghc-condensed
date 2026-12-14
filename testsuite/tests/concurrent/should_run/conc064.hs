-- test for bug #1067

import Data.Eq ((==))
import Control.Monad ((>>=), (>>))
import Prelude (fromInteger)
import Data.List (replicate)
import Data.Either (Either(Left, Right))
import Data.Function (($))
import Control.Monad (Monad(return))
import Data.Int (Int)
import Prelude (sequence_, Num((*), (-)))
import Control.Concurrent
import Control.Exception

main = do
         master <- myThreadId
         test master 10
         -- make sure we catch a final NonTermination exception to get
         -- a consistent result.
         threadDelay (10 * one_second)

test _ 0 = return ()
test tid n = do
  e <- try threads
  case e of
    Left NonTermination -> test tid (n-1)
    Right _ -> return ()
 where
    threads = do sequence_ $ replicate 3 $
                          forkIO $ do _ <- myThreadId
                                     --putStrLn ("Start " ++ show t)
                                      threadDelay one_second
                                     --putStrLn ("End " ++ show t)
                                      throwTo tid NonTermination
                                     --putStrLn ("Thrown " ++ show t)
                 threadDelay (10 * one_second)

one_second :: Int
one_second = 100000
