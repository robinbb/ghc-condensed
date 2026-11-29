{-# LANGUAGE TypeFamilies, GADTs #-}

module T8368a where

import Prelude  -- prelude-imports: no dump; list the names by hand

data family Fam a b
data instance Fam Int b where
  MkFam :: Fam Bool b
  