-- a prefix minus precedence test

import Prelude (fromInteger, negate)
import Data.Int (Int)
import Text.Show (shows)
import System.IO (putStr)
import Prelude (Num((*)), (^))
f :: Int -> Int -> Int -> Int
f x y z = - x * y ^ z

main = putStr (shows (f 5 2 3) "\n")
