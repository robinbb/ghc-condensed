module T22688a where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Foo m a

instance Foo m where
  fmap _ x = case x of
