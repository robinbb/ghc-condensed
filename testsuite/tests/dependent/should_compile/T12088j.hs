{-# LANGUAGE TypeFamilies #-}
module T12088j where

import Data.Bool (Bool(True))
import Data.Int (Int)

type family Open a
type instance Open Int = Bool

type family F a :: Open a
type instance F Int = True
