-- !!! lazy name conflict reporting for data constructors
module M where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Mod164_A
import Mod164_B

f x = 
  case x of
    D1 -> 'a'

