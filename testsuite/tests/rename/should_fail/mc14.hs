-- Test for transform list comp which should work for monad comp as well:
--
-- Test trying to use a function bound in the list comprehension as the group function

{-# OPTIONS_GHC -XMonadComprehensions -XTransformListComp #-}

module RnFail049 where

import Data.Eq ((==))
import Control.Monad (fail, fmap, guard, return, (>>=), (>>))
import Control.Monad.Zip (mzip)
import Prelude (fromInteger, fromRational, negate)

import Data.List(inits, tails)

functions :: [[a] -> [[a]]]
functions = [inits, tails]

output = [() | _f <- functions, then group using f]


