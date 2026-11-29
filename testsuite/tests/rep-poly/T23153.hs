module T23153 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts

f :: forall r s (a :: TYPE (r s)). a -> ()
f = f

g h = f (h ())
