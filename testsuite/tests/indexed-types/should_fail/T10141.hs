{-# LANGUAGE TypeFamilies #-}

module T10141 where

import Prelude  -- prelude-imports: no dump; list the names by hand

type family G (a :: k) where
   G Int  = Bool
   G Bool = Int
   G a    = a
