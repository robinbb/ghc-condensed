module T20609a where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- Declarations in this module used to be accepted by GHC
-- before `forall` became a keyword (#23719).

data MyRecord a = R { forall :: a }

x = forall (R { forall = () })
f (R { forall = r }) = r
