-- Test trying to use a function bound in the list comprehension as the group function

{-# OPTIONS_GHC -XTransformListComp #-}

module RnFail049 where

import Prelude

import Data.List(inits, tails)

functions :: [[a] -> [[a]]]
functions = [inits, tails]

output = [() | _f <- functions, then group using f]


