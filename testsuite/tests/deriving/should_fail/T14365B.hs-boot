{-# LANGUAGE StandaloneDeriving #-}
module T14365B where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Foo a
  deriving (Functor)

deriving instance Foldable Foo
