module DepB where

import Prelude  -- prelude-imports: no dump; list the names by hand

import DepA

data B = B A
