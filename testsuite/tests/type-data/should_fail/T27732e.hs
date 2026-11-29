{-# LANGUAGE TypeData, LinearTypes #-}
module T27732e where

import Prelude  -- prelude-imports: no dump; list the names by hand

type data T where
  MkT :: Int %1 -> T
