module T21694 where

import Data.Eq ((==))
import Prelude (fromInteger)

import Data.Int (Int)
import Prelude (Num((-)))

-- f should get arity 4
f x = let j 0 = \ a b _c -> (a,x,b)
          j n = j (n-1 :: Int)
      in j 20
