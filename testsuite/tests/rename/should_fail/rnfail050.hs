-- Test trying to use a function bound in the list comprehension as the transform function

{-# OPTIONS_GHC -XTransformListComp #-}

module RnFail048 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.List (take)

functions :: [[a] -> [a]]
functions = [take 4, take 5]

output = [() | _f <- functions, then f]


