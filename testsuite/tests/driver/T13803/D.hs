{-# LANGUAGE TypeFamilies #-}
module D (D) where

import Data.Int (Int)

type family D a
type instance D Int = Int
