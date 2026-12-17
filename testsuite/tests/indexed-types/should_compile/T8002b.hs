{-# LANGUAGE Haskell2010 #-}
module T8002b where

import Data.Int (Int)

type family Rep a
type instance Rep Int = Int
