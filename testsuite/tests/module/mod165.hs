-- !!! lazy name conflict reporting for data constructors (pt.2)
module M where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Mod164_A as A
import Mod164_B as A

f x = 
  case x of
    A.D1 -> 'a'

