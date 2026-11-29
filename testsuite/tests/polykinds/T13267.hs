{-# LANGUAGE ConstraintKinds #-}
module T13267 where

import Prelude  -- prelude-imports: no dump; list the names by hand

type C1 a = (Show (a -> Bool))

instance C1 Int where

type C2 a = (Show Bool, Show Int)

instance C2 Int where
