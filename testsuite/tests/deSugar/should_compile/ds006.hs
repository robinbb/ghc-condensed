-- !!! ds006 -- v | True = v+1 | False = v (dead code elim)
--
module ShouldCompile where

import Prelude

v | True  = v + 1
  | False = v
