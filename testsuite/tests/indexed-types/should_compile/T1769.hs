{-# LANGUAGE StandaloneDeriving #-}

module T1769 where

import Prelude


data family T a
-- deriving instance Functor T

data instance T [b] = T1 | T2 b
deriving instance Eq b => Eq (T [b])
