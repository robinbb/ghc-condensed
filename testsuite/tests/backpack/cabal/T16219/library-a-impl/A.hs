module A where

import Prelude  -- prelude-imports: no dump; list the names by hand

newtype A = A { unA :: Int }

showA :: A -> String
showA = show . unA
