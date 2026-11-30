-- !!! Test that List.sortBy is stable.

import Prelude (fromInteger)
import Data.List (zip)
import Data.Ord (Ord(compare))
import System.IO (print)
import Data.List (sortBy)

main = print (sortBy (\(a,b) (a',b')->compare a a')
                ([1,1,1,1,1,1,1,1,1,1]`zip`[1..10]))
