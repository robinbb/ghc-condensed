{-# LANGUAGE TypeData #-}
module T27732c where

import Prelude  -- prelude-imports: no dump; list the names by hand

type data T a = Cons {-# UNPACK #-} a
