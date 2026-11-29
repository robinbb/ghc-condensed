{-# LANGUAGE TypeFamilies #-}
module OverloadedRecFlds10_A where

import Data.Int (Int)

data family F a
data instance F Int = MkFInt { foo :: Int }
