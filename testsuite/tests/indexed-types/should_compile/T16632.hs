module T16632 where

import Prelude

type family F a b c
type instance F Char b Int = ()
