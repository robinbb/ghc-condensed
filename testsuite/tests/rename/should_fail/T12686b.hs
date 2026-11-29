module T12686b where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Bad = MkBad {
  a :: Int,
  b :: Either Int 'a }
-- The 'a should be rejected in a civilised way