{-# LANGUAGE GHC2021 #-}
module T10598_fail4 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Bar = Bar
  deriving stock Eq
