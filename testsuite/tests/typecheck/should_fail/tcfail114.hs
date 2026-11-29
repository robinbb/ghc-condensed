-- Killed GHC 5.04.2

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

class Foo a where
  foo :: a -> ()

data Bar = Bar { bar :: () }

test :: Bar
test = undefined { foo = () }
        -- The point is that foo is a class method,
        -- but not a record selector
