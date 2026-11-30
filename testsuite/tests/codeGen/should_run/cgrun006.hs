import Prelude (fromInteger)
import Data.List (length, take)
import Data.Int (Int)
import System.IO (print)
main = print (length thirteen_ones)
     where
        thirteen_ones   = take (13::Int) ones

        ones :: [Int]
        ones            = 1 : ones
