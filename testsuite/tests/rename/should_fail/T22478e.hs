{-# LANGUAGE NoTypeApplications #-}
module T where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Proxy a = P

f (P @[_a,_b])    = ()
g (P @1)        = ()
h (P @(_t @_k))   = ()
j (P @(_t :: k)) = ()
k (P @('(_a,_b))) = ()
l (P @"str")    = ()
d (P @'c')      = ()
e (P @'True)    = ()
