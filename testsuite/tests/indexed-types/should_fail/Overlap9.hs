{-# LANGUAGE TypeFamilies #-}

module Overlap9 where

import Data.List (length)
import Data.Bool (Bool)
import Data.Int (Int)
import Text.Show (Show(show))

type family F a where
  F Int = Bool
  F a   = Int

g :: Show a => a -> F a
g x = length (show x)



