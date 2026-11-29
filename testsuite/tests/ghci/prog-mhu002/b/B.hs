module B where

import Prelude  -- prelude-imports: no dump; list the names by hand

foo = 50

class Test a where
  test :: a -> String

instance Test Int where
  test = show
