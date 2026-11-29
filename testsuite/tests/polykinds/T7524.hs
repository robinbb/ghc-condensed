{-# LANGUAGE TypeFamilies #-}
module T7524 where

import Prelude  -- prelude-imports: no dump; list the names by hand

type family F (a :: k1) (b :: k2)
type instance F a a = Int
type instance F a b = Bool
