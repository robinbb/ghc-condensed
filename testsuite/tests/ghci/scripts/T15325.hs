{-# OPTIONS_GHC -fdefer-type-errors #-}
module T15325 where

import Prelude (fromInteger)

class PolyList e where
     polyList :: e -> ()

f :: PolyList e => e -> ()
f x = polyList x

plh :: ()
plh = f 0
