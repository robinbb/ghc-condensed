-- Uses of built-in syntax should provoke a decent error message

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

data T0 = ()
data T3= (,,,)
data Nil = []
data List = Int : Bool 

