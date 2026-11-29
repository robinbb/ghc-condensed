{-# LANGUAGE TypeData #-}
module TDStrictnessGADT where

import Prelude  -- prelude-imports: no dump; list the names by hand

type data T a where
     Cons :: !a -> T a
