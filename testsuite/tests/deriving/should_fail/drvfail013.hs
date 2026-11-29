
-- Test for trac #1588: unrequested generalized newtype deriving?

import Prelude  -- prelude-imports: no dump; list the names by hand
newtype MaybeT  m a = MaybeT  { runMaybeT  :: m (Maybe a) } deriving Eq

data    MaybeT' m a = MaybeT' { runMaybeT' :: m (Maybe a) } deriving Eq
