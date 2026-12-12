-- Test for transform list comp which should work for monad comp as well:
--
-- Test trying to use a function bound in the list comprehension as the transform function

{-# OPTIONS_GHC -XMonadComprehensions -XTransformListComp #-}

module RnFail048 where

import Data.Eq ((==))
import Control.Monad (fail, fmap, guard, return, (>>=), (>>))
import Control.Monad.Zip (mzip)
import Prelude (fromInteger, fromRational, negate)

import Data.List (take)

functions :: [[a] -> [a]]
functions = [take 4, take 5]

output = [() | _f <- functions, then f]


