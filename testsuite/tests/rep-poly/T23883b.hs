module T23883b where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts

setField :: forall a_rep (a :: TYPE a_rep). a -> ()
setField x _ = ()
