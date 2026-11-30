-- !!! ds006 -- v | True = v+1 | False = v (dead code elim)
--
module ShouldCompile where

import Prelude (fromInteger)

import Data.Bool (Bool(False, True))
import Prelude (Num((+)))

v | True  = v + 1
  | False = v
