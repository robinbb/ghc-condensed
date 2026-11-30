-- !! answer: 65532

import Prelude (fromInteger)
import Data.Int (Int)
import System.IO (print)
import Prelude (Num((*), (+), (-)))
main = print foo

foo :: Int
foo = ((1 + 2 + 32767 - 4) * 6) --later? `div` 3
