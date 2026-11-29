{-# LANGUAGE TypeFamilies #-}

module T6018Cfail where

import Data.Bool (Bool)
import Data.Char (Char)
import Data.Int (Int)

import T6018Bfail

type instance H Int  Char Bool = Bool
type instance H Char Bool Int  = Int
