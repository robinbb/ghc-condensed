-- !!! data ctor (re-)exportation 
module M (T(M1), M2) where

import Prelude  -- prelude-imports: no dump; list the names by hand

data T = M1 Int | M2 Int

