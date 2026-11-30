import Control.Monad ((>>=))
import Data.List (filter, map, (++))
import Data.Function (($))
import Data.Ord (Ord((<=), (>)))
import Data.Int (Int)
import Text.Read (read)
import System.IO (IO, print)
import System.Environment

qsort :: [Int] -> [Int]
qsort [] = []
qsort (a:as) = qsort left ++ [a] ++ qsort right
  where (left,right) = (filter (<=a) as, filter (>a) as)

main :: IO()
main = do
  args <- getArgs
  print $ qsort $ map read $ args
