{-# LANGUAGE TypeData #-}

module T25899e2
  ( type T(data MkT)  -- rejected: MkT not in the data namespace
  ) where

import Prelude  -- prelude-imports: no dump; list the names by hand

type data T = MkT
