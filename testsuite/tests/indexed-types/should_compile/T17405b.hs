{-# LANGUAGE TypeFamilyDependencies #-}
module T17405b where

import Data.Bool (Bool)
import Data.Int (Int)

type family F2 a
type instance F2 Int = Bool
