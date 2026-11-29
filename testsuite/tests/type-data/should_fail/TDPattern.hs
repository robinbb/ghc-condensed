{-# LANGUAGE TypeData #-}
module TDPattern where

import Prelude  -- prelude-imports: no dump; list the names by hand

type data Nat = Zero | Succ Nat

-- Zero is not a data constructor
f Zero = 0
