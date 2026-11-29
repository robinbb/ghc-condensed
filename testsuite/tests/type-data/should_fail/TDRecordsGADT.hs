{-# LANGUAGE TypeData #-}
{-# LANGUAGE GADTs #-}
module TDRecordsGADT where

import Prelude  -- prelude-imports: no dump; list the names by hand

type data Record a where
    Cons :: { field :: a } -> Record a
