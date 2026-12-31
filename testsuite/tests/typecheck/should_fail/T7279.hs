{-# LANGUAGE UndecidableInstances #-}
module T7279 where

import Prelude

data T a = MkT

instance (Eq a, Show b) => Eq (T a)
