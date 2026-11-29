{-# LANGUAGE TypeFamilies #-}
module T19688 where

import Data.Int (Int)

data family D (a :: k)
data instance D Int = DInt
