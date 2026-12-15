{-# LANGUAGE TypeFamilies #-}
{-# LANGUAGE TypeApplications #-}
module MoreExplicitForalls where

import Data.Bool (Bool)
import Data.Int (Int)
import Prelude (Double)

import Data.Proxy

data family F1 a
data instance forall (_x :: Bool). F1 (Proxy _x) = MkF

class C a where
  type F2 a b

instance forall a. C [a] where
  type forall _b. F2 [a] _b = Int


type family G a b where
  forall _x _y. G [_x] (Proxy _y) = Double
  forall z.   G z   z         = Bool
