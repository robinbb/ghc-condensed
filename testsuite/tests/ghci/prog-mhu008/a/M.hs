module M (T (..)) where

import Prelude  -- prelude-imports: no dump; list the names by hand

newtype T = MkT Int
  deriving (Eq, Ord)
