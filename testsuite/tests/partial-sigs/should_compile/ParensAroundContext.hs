{-# LANGUAGE PartialTypeSignatures #-}
module ParensAroundContext where

import Prelude

f :: (_) => a -> a -> Bool
f x y = x == y
