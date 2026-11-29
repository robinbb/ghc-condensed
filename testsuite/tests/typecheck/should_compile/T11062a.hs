{-# LANGUAGE TypeFamilies #-}
module T11062a where
import Data.Bool (Bool)
import Data.Int (Int)
import {-# SOURCE #-} T11062
type instance F Int = Bool
