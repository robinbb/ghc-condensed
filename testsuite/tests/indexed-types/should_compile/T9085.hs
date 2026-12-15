{-# LANGUAGE TypeFamilies #-}

module T9085 where

import Data.Bool (Bool)
import Data.Int (Int)

type family F a where
  F _ = Int
  F Bool = Bool
