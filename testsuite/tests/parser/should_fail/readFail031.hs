module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

class Foo o where
  (:+) :: o -> o -> o
