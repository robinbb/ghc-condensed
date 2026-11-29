-- !!! Conflicting re-exportation of class methods
module Mod145(module Mod145, module Mod145_A) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Mod145_A

class C1 a where
  m1 :: a -> Int


