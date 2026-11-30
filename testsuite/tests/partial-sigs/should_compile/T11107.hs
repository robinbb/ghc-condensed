{-# LANGUAGE PartialTypeSignatures #-}
module T11107 where

import Prelude (fromInteger)

import Data.Either (Either(Left))
import Data.Bool (Bool)
import Data.Int (Int)

e :: Int `_` Bool
e = Left 0