module PLib where

import Prelude  -- prelude-imports: no dump; list the names by hand

p = 'e'

instance {-# OVERLAPPING #-} Show [Char] where
  show _ = "empty"
