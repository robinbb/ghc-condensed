{-# OPTIONS_GHC -fno-warn-redundant-constraints #-}
{-# LANGUAGE TypeFamilies #-}

module T4200 where

import Prelude (fromInteger)

import Data.Int (Int)
import Prelude (type (~))

import Data.Kind (Type)

class C a where
  type In a :: Type
  op :: In a -> a -> Int

-- Should be ok; no -XUndecidableInstances required
instance (In c ~ Int) => C [c] where 
  type In [c] = In c
  op _ _ = 3
