-- !!! Array - accessing empty arrays
-- 
-- empty arrays are legal, but indexing them is undefined!
--
import Prelude (fromInteger)
import Data.Int (Int)
import System.IO (print)
import Data.Array

main =
 let 
  a1 = array (1::Int,0) [(1,'a')]
 in
 print (a1!0)
