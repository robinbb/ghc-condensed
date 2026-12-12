-- #1806

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Foo = (:::)

foo (_x ::: _y) = ()
