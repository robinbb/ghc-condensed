import Prelude
import Control.Concurrent

main = do
  _ <- forkIO $ do threadDelay  100000; putStrLn "child"
  _ <- getLine
  putStrLn "parent"
