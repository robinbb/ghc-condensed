{-# LANGUAGE TypeFamilies #-}
module T13915a_Foo where

import Data.Int (Int)

data family T a
data instance T Int = MkT
