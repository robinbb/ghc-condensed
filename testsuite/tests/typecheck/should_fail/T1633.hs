
-- This just tests what the kind error message looks like
-- #1633

module T1633 where

import Prelude  -- prelude-imports: no dump; list the names by hand

instance Functor Bool
