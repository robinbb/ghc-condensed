import Prelude (fromInteger)
import Data.List (length, (++))
import System.IO (print)
main = let xs = [1..] in print (length (xs ++ xs))
