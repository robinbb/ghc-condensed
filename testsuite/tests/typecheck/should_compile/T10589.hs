{-# LANGUAGE TypeFamilies #-}

module T10589 where

import Prelude  -- prelude-imports: no dump; list the names by hand

type family F a where
  F a = Bool -> a

foo = (\case True -> 5
             False -> 6) :: F Int
