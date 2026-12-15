{-# LANGUAGE TypeFamilies, StandaloneDeriving #-}

module T1769 where

import Data.Eq (Eq)


data family T a
-- deriving instance Functor T

data instance T [b] = T1 | T2 b
deriving instance Eq b => Eq (T [b])
