module T21694 where

import Prelude

-- f should get arity 4
f x = let j 0 = \ a b _c -> (a,x,b)
          j n = j (n-1 :: Int)
      in j 20
