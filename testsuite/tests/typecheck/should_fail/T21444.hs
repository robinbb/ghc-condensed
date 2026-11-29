
module T21444 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data S = MkS { foo, bar, baz :: Int }
data T = MkT { foo, bar, baz :: Int }

blah x = x { foo = 1, bar = 2, baz = 3 }
