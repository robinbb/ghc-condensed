{-# LANGUAGE TypeFamilies #-}
module T11164b where

import Data.Int (Int)

import T11164a

data instance T Int = MkT
