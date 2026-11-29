module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- !!! Duplicate instances

data B = C

class A a where
 op :: a -> Bool

instance A B where
 op C = True

instance A B where
 op C = True


