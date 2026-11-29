{-# LANGUAGE TypeFamilies #-}
module Stuff where

import Prelude  -- prelude-imports: no dump; list the names by hand

data family T a

data instance T Int = T Int

test :: String
test =
  "test"
