{-# LANGUAGE PatternSynonyms #-}
{-# OPTIONS_GHC -fdefer-type-errors #-}
module T15692 where

import Prelude

data F x where
  FS :: F (f a) -> F a

pattern FS' = FS False
