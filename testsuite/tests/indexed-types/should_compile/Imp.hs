{-# LANGUAGE TypeFamilies #-}

module Imp
where

import Prelude (error)
import Data.Bool (Bool)
import Data.Int (Int)

import Exp (C(foo), T, S)

instance C Int where
  data T Int = TInt
  foo = error "foo: not implemented"

data instance S Int Bool = SIntBool
