import Control.Monad ((>>=))
import Prelude (fromInteger)
import Data.List (length)
import Data.Function (($))
import Control.Monad (Monad(return))
import Data.Int (Int)
import System.IO (IO, putStrLn)
import Control.Exception

{-# NOINLINE infiniteList #-}
infiniteList :: [Int]
infiniteList = [1..]


heapOverflow :: IO ()
heapOverflow = do
  _ <- evaluate $ length infiniteList -- Force the list
  _ <- evaluate infiniteList -- So that the list cannot be garbage collected.
  return ()

main :: IO ()
main = heapOverflow `catch` \x -> case x of
  HeapOverflow -> putStrLn "Heap overflow caught!"
  _ -> throwIO x
