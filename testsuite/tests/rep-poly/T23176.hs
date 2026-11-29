module T23176 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts

f = outOfScope :: (_ :: TYPE (r s))
(g :: _) = outOfScope :: (_ :: TYPE (r s))
