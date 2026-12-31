{-# LANGUAGE TypeApplications #-}
module T13902 where

import Prelude

f :: a -> a
f x = x

g :: Int
g = f @Int 42 5
