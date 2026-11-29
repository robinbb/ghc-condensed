module ShouldFail where
import Prelude  -- prelude-imports: no dump; list the names by hand
import Data.Array

-- !!! inadvertently using => instead of ->

f :: (Array a) => a -> b
f x = x
