module WarningCategoryInvalid {-# WARNING in "invalid-category1" "Invalid category 1" #-} where

import Prelude  -- prelude-imports: no dump; list the names by hand

{-# WARNING in "x-IN VALID-category2" wurble "Invalid category 2" #-}
wurble :: ()
wurble = ()
