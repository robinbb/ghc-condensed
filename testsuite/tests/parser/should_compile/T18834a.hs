module T18834a where

import Prelude (fromInteger)

import Data.Function (($))
import Prelude (even)

(%) = ($)
($$) = ($)

x = even $0
y = even $$0
z = even %0
