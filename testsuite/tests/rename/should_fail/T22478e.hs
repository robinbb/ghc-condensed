{-# LANGUAGE NoTypeApplications #-}
module T where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Proxy a = P

f (P @[a,b])    = ()
g (P @1)        = ()
h (P @(t @k))   = ()
j (P @(t :: k)) = ()
k (P @('(a,b))) = ()
l (P @"str")    = ()
d (P @'c')      = ()
e (P @'True)    = ()
