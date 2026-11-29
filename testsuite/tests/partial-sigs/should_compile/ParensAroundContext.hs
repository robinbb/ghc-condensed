{-# LANGUAGE PartialTypeSignatures #-}
module ParensAroundContext where

import Data.Bool (Bool)
import Data.Eq (Eq((==)))

f :: (_) => a -> a -> Bool
f x y = x == y
