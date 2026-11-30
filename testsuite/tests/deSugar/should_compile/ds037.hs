-- !!! AbsBinds with tyvars, no dictvars, but some dict binds
--
module ShouldCompile where

import Prelude (fromInteger)

import Data.Tuple (fst)
import Data.Int (Int)
import Prelude (Num((+)))

f x y = (fst (g y x), x+(1::Int))
g x y = (fst (f x y), y+(1::Int))
