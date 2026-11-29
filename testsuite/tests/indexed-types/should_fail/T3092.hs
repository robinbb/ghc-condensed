{-# LANGUAGE TypeFamilies #-}
module T3092 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data T a = T1 a
data instance T Int = T2 Char

type S b = b
type instance S Int = Char
 
