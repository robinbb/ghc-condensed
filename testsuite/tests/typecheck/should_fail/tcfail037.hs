-- !!! PreludeCore entities cannot be redefined at the top-level
--
module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

data NUM = ONE | TWO

f a b = a + b
f :: NUM -> NUM -> NUM

ONE + ONE = TWO

