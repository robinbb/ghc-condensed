-- Killed a test compiler, so I thought it was worth including

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

f :: a -> [a]
f x = g x
    where
      g y = if y  then [] else [y]
