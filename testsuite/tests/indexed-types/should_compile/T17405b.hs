{-# LANGUAGE TypeFamilyDependencies #-}
module T17405b where

import Prelude

type family F2 a
type instance F2 Int = Bool
