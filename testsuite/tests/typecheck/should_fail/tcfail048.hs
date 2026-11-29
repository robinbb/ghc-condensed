module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

class (B a) => C a where
 op1 :: a -> a
