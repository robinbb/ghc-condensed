module UnpackDataCon where

import Prelude  -- prelude-imports: no dump; list the names by hand

data T = {-# UNPACK #-} MkT
