{-# LANGUAGE TypeFamilies, GADTs #-}

module T8368 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Foo = Bar

data family Fam a
data instance Fam a where
  MkFam :: Foo
  