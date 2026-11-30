-- Tests that `last` successfully fuses.

import Prelude (fromInteger)
import Data.List (filter, last)
import Data.Function (($))
import Data.Int (Int)
import System.IO (IO, print)
import Prelude (odd)
main :: IO ()
main = print $ last $ filter odd $ [1::Int ..10000000]
