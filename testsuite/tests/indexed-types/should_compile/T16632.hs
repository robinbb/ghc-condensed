{-# LANGUAGE TypeFamilies #-}
module T16632 where

import Data.Char (Char)
import Data.Int (Int)

type family F a b c
type instance F Char b Int = ()
