-- #2490
module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- All these sections are illegal

f x = [ (`head` x, ())
      , (+ x, ())
      , ((), + x)
      , ((), + x, ())
      , ((), x +) ]
