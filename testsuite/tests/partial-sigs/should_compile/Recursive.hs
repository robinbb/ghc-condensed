{-# LANGUAGE PartialTypeSignatures #-}
module Recursive where

import Data.Bool (Bool(True))
import Prelude (undefined)

orr :: a -> a -> a
orr = undefined

g :: _
g = f `orr` True

f :: _
f = g
