{-# LANGUAGE TypeData #-}
module T27732d where

import Prelude  -- prelude-imports: no dump; list the names by hand

type data T a = Cons {-# NOUNPACK #-} a
