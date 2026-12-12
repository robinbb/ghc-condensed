-- from Jon Hill
module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

buglet = [ x | (x,_y) <- buglet ]
