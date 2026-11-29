module T22513e where

import Prelude (id)  -- in scope on purpose: the warning below is about it

data T (a :: id) = MkT