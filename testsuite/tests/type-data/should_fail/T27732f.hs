{-# LANGUAGE TypeData, LinearTypes, UnicodeSyntax #-}
module T27732f where

import Prelude  -- prelude-imports: no dump; list the names by hand

type data T where
  MkT :: Int ⊸ T
