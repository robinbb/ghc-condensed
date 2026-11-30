-- !!! Array - empty arrays
-- 
-- print a couple of them to try to expose empty arrays 
-- to a GC or two.
import Prelude (fromInteger)
import Data.List (repeat, take)
import Data.Function (($))
import Data.Int (Int)
import System.IO (print)
import Data.Array

main =
 let 
  a1 = array (1,0) []
 in
 print (take 300 $ repeat (a1 :: Array Int Int))
