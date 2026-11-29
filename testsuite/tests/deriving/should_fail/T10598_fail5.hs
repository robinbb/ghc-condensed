{-# LANGUAGE GHC2021 #-}
module T10598_fail5 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Foo = Foo
  deriving Eq
  deriving Ord
