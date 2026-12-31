{-# LANGUAGE PartialTypeSignatures #-}
module Recursive where

import Prelude

orr :: a -> a -> a
orr = undefined

g :: _
g = f `orr` True

f :: _
f = g
