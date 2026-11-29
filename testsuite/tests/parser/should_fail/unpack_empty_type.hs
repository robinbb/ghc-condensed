module UnpackEmptyType where

import Prelude  -- prelude-imports: no dump; list the names by hand

data T = T { t :: {-# UNPACK #-} }
