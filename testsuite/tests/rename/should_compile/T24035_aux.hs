module T24035_aux (R1(..), R2(..)) where

import Prelude  -- prelude-imports: no dump; list the names by hand

data R1 = MkR1 {ra :: Int, rb :: Bool}
data R2 = MkR2 {ra :: Int, rb :: Bool}
