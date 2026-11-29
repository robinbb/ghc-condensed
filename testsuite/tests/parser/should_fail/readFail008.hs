module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- strictness annotations on the argument to a newtype constructor
-- are not allowed.
newtype N a = T ![a]
