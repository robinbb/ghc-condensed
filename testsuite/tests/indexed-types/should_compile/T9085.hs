{-# LANGUAGE TypeFamilies #-}

module T9085 where

import Data.Bool (Bool)
import Data.Int (Int)

type family F a where
  F a = Int
  F Bool = Bool
