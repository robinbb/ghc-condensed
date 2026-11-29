module Fail where

import Prelude  -- prelude-imports: no dump; list the names by hand

f x = foldl (+) [1 .. x] 'a'
