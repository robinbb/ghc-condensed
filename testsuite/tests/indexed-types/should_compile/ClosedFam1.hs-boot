{-# LANGUAGE TypeFamilies #-}

module ClosedFam1 where

import Data.Maybe (Maybe)
import Data.Bool (Bool)
import Data.Int (Int)

type family Foo b where
  Foo Int = Bool
  Foo [different] = Maybe different