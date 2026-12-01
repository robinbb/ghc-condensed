{-# LANGUAGE TypeFamilies #-}

module T8469a (F) where

import Data.Bool (Bool)
import Data.Int (Int)

type family F a
type instance F Int = Bool
