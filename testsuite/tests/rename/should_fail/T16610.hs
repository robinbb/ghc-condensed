module T16610 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Foo = Foo
instance Eq Foo where
  {-# INLINE wrong #-}
  wrong _ = True
