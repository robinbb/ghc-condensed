
module T25899c where

import Data.Int (Int)

import T25899c_helper (T(..))   -- imports T, P and f
import Prelude (error)

g :: T -> Int
g (P {f = x}) = x
g _ = error "g: unexpected argument"
