{-# LANGUAGE TypeFamilies #-}

module DodgyA(C(..), X(..)) where

import Data.Bool (Bool)
import Data.Int (Int)

class C a where
  data X a

instance C Int where
  data X Int = X1 Bool
