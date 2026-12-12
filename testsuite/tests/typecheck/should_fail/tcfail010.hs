module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

q :: [Int] -> [Int]
q = \ (_y:z) -> z+2
