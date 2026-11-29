{-# LANGUAGE GHC2021 #-}
-- !!! Check that using a label belonging to another constructor
-- !!! is flagged as being incorrect.
module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

data F
 = F { x :: Int }
 | G { y :: Int }

z :: F
z = F { y = 2 }

