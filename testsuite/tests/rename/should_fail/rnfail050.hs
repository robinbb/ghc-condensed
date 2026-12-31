-- Test trying to use a function bound in the list comprehension as the transform function

{-# OPTIONS_GHC -XTransformListComp #-}

module RnFail048 where

import Prelude

functions :: [[a] -> [a]]
functions = [take 4, take 5]

output = [() | _f <- functions, then f]


