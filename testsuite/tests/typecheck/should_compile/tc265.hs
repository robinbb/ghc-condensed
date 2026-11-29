{-# LANGUAGE TypeFamilies #-}

module Tc265 where

import Data.Bool (Bool)
import Data.Int (Int)

data T a = MkT (F a)
type family F a where
  F (T a) = a
  F (T Int) = Bool
