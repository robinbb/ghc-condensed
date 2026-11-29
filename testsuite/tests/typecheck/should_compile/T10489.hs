module T10489 where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- Triggered an ASSERT in a debug build at some point.
convert d = let d' = case d of '0' -> '!' in d'
