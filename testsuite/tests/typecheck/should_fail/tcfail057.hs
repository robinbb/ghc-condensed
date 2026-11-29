module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- !!! inadvertently using -> instead of =>

f :: (RealFrac a) -> a -> a
f x = x
