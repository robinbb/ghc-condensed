{-# LANGUAGE TypeFamilies, StandaloneDeriving #-}

-- Crashed 6.12

module T1769 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data family T a
deriving instance Functor T
