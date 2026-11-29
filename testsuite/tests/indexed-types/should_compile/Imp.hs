{-# LANGUAGE TypeFamilies #-}

module Imp
where

import Data.Bool (Bool)
import Data.Int (Int)

import Exp (C, T, S)

instance C Int where
  data T Int = TInt

data instance S Int Bool = SIntBool
