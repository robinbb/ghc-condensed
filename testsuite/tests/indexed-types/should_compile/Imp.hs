
module Imp
where

import Prelude

import Exp (C(foo), T, S)

instance C Int where
  data T Int = TInt
  foo = error "foo: not implemented"

data instance S Int Bool = SIntBool
