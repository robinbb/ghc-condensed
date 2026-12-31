-- !!! Test that List.sortBy is stable.

import Prelude
import Data.List (sortBy)

main = print (sortBy (\(a,_) (a',_)->compare a a')
                ([1,1,1,1,1,1,1,1,1,1]`zip`[1..10]))
