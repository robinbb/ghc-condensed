module NoParent (A(x)) where

import Prelude  -- prelude-imports: no dump; list the names by hand

data A = A
data B = B { x :: Int }
data C = C { x :: String }
