-- Test for transform list comp which should work for monad comp as well:
--
-- Test trying to use a function bound in the list comprehension as the transform function

{-# OPTIONS_GHC -XMonadComprehensions -XTransformListComp #-}

module RnFail048 where

import Prelude
import Control.Monad (guard)
import Control.Monad.Zip (mzip)

functions :: [[a] -> [a]]
functions = [take 4, take 5]

output = [() | _f <- functions, then f]


