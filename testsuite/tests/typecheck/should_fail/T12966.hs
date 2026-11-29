module T12966 where
import Prelude  -- prelude-imports: no dump; list the names by hand
-- This should fail with a proper error message, not a compiler panic.
type Maybeify c = forall d. (c d) => ((~) (Maybe d))
