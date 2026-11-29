{-# LANGUAGE TypeFamilies #-}
module T13981B where
import Data.Int (Int)
import {-# SOURCE #-} T13981A
import T13981F
type instance F T = Int
