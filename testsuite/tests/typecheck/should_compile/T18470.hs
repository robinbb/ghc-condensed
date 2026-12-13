{-# LANGUAGE TypeFamilies #-}

module T18470 () where

import Data.Bool (Bool)
import Data.Int (Int)

type family Closed x where
  Closed Int = Bool
