import Control.Monad ((>>))
import Data.List (map)
import Text.Read (read)
import System.IO (print)
import Prelude (Double, Float)
main = do
  print (map read strange_nums :: [Float]) 
  print (map read strange_nums :: [Double]) 
  where
   strange_nums = ["Infinity","NaN", "-Infinity"]
