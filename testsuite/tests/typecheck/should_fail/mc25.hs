-- Checks that using the "by" clause in a transform requires a function parameter

{-# OPTIONS_GHC -XMonadComprehensions -XTransformListComp #-}

module ShouldFail where

import Control.Monad.Zip (mzip)

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.List(take)

z = [x | x <- [1..10], then group by x using take ]

