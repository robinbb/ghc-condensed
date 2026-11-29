-- !!! tests for InstOpErr
module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Foo = Bar | Baz

f x = x > Bar
