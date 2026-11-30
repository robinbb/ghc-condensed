module T12966 where
-- This should fail with a proper error message, not a compiler panic.
import Prelude  -- prelude-imports: no dump; list the names by hand

type Maybeify c = forall d. (c d) => ((~) (Maybe d))
