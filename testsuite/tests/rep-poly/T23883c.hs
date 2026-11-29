module T23883c where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts

setField :: forall r s (a :: TYPE (r s)). a -> ()
setField x _ = ()
