
module T8044 where

import Prelude

data X a where
  XInt :: X Int
  XBool :: X Bool
  XChar :: X Char

type family Frob a where
  Frob Int = Int
  Frob _   = Char

frob :: X a -> X (Frob a)
frob XInt = XInt
frob _    = XChar
