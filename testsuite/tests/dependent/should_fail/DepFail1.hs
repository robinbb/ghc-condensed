
module DepFail1 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Proxy k (a :: k) = P

z :: Proxy Bool
z = P

a :: Proxy Int Bool
a = P
