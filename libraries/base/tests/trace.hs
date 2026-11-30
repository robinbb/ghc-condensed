import Control.Monad ((>>))
import Prelude (fromInteger)
import Data.List (length, take)
import Data.Function (($))
import Data.Int (Int)
import System.IO (IO, print, putStrLn)
import Debug.Trace

main :: IO ()
main = do
  putStrLn $ trace "one" "two"
  putStrLn $ traceShow (3 :: Int) "four"
  putStrLn $ traceId "five"
  print $ traceShowId (6 :: Int)
  putStrLn $ traceWith (take 3) "seven"
  putStrLn $ traceShowWith length "eight"
  traceIO "nine"
  traceM "ten"
