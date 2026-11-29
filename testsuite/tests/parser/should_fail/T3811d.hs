
module T3811d where

import Prelude  -- prelude-imports: no dump; list the names by hand

data D a = D a

class C b (D Char) b

