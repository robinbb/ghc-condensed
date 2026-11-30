-- test for #949: the -hy heap profile should not include
-- "stg_ap_2_upd" or similar

import Prelude (fromInteger)
import Data.List (length, map)
import Control.Monad (Monad(return))
import Prelude (Num((+)), seq)
main = length xs `seq` return xs
  where xs = map (+1) [1..1000000]
