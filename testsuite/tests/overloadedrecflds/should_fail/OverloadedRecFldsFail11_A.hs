module OverloadedRecFldsFail11_A where

import Data.Bool (Bool)
import Data.Int (Int)

{-# WARNING foo "Warning on a record field" #-}
data S = MkS { foo :: Bool }
data T = MkT { foo :: Int }
