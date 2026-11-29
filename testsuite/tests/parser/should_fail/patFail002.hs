module PatFail002 where

import Prelude  -- prelude-imports: no dump; list the names by hand

f (let a = x in a) = _
