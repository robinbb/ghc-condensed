{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE TypeFamilies #-}
module T13420 where

import Data.Bool (Bool)
import Data.Char (Char)
import Data.Int (Int)
import Prelude (Double)

type family F a where
  F [Int] = Bool
  F [a]   = Double
  F (a b) = Char
