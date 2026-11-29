{-# LANGUAGE GADTs #-}
module T18191 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Z a where
  MkZ1 :: forall a. forall b. { unZ1 :: (a, b) } -> Z (a, b)
  MkZ2 :: Eq a => Eq b => { unZ1 :: (a, b) } -> Z (a, b)
