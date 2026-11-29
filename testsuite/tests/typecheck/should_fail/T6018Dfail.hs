{-# LANGUAGE TypeFamilies #-}

module T6018Dfail where

import Data.Bool (Bool)
import Data.Char (Char)
import Data.Int (Int)

import T6018Bfail

type instance H Bool Int  Char = Int
