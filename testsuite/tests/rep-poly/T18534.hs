
module Test where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts

data Test (a :: TYPE r) = Test !a
